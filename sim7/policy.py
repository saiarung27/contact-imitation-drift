"""Two chunked imitation policies on low-dim state (16 obs dims -> chunks of 7-dim actions).
ChunkMLP: deterministic behavior cloning that outputs a chunk of H actions (action chunking as in ACT, without the
  transformer and CVAE). DiffusionMLP: a small diffusion policy (DDPM training, deterministic DDIM sampling) over the
  same chunk, with an MLP denoiser instead of the original 1D U-Net. With a fixed initial noise, DDIM sampling is a
  smooth deterministic map from observation to chunk, which is what the drift measurement needs."""
import numpy as np, torch, torch.nn as nn
H = 16; OBS = 16; ACT = 7; EXEC = 8

def mlp(i, o, w=512, n=3):
    L = []; d = i
    for _ in range(n): L += [nn.Linear(d, w), nn.Mish()]; d = w
    return nn.Sequential(*L, nn.Linear(d, o))

class Norm:
    def __init__(self, x): self.lo = x.min(0); self.hi = x.max(0); self.hi = np.where(self.hi - self.lo < 1e-6, self.lo + 1, self.hi)
    def f(self, x): return 2*(x - self.lo)/(self.hi - self.lo) - 1
    def b(self, y): return (y + 1)/2*(self.hi - self.lo) + self.lo

class ChunkMLP(nn.Module):
    def __init__(self): super().__init__(); self.net = mlp(OBS, H*ACT)
    def forward(self, o): return self.net(o).view(-1, H, ACT)

class DiffusionMLP(nn.Module):
    def __init__(self, T=100):
        super().__init__(); self.T = T
        b = torch.linspace(1e-4, 0.02, T); self.register_buffer("abar", torch.cumprod(1 - b, 0))
        self.net = mlp(OBS + H*ACT + 32, H*ACT, w=768, n=4)
    def temb(self, t):
        f = torch.exp(-np.log(1e4)*torch.arange(16, dtype=torch.float32)/16)
        x = t.float()[:, None]*f[None]; return torch.cat([x.sin(), x.cos()], 1)
    def eps(self, o, x, t): return self.net(torch.cat([o, x.flatten(1), self.temb(t)], 1)).view(-1, H, ACT)
    def loss(self, o, a):
        t = torch.randint(0, self.T, (len(o),)); n = torch.randn_like(a); ab = self.abar[t][:, None, None]
        return ((self.eps(o, ab.sqrt()*a + (1 - ab).sqrt()*n, t) - n)**2).mean()
    @torch.no_grad()
    def sample(self, o, x, steps=10):
        ts = torch.linspace(self.T - 1, 0, steps).long()
        for i, t in enumerate(ts):
            ab = self.abar[t]; e = self.eps(o, x, t.repeat(len(o)))
            x0 = ((x - (1 - ab).sqrt()*e)/ab.sqrt()).clamp(-1.5, 1.5)
            abn = self.abar[ts[i+1]] if i + 1 < len(ts) else torch.tensor(1.0)
            x = abn.sqrt()*x0 + (1 - abn).sqrt()*e
        return x

class Runner:
    """Wraps a trained model for rollouts: replans every EXEC steps (open-loop execution of the chunk in between)."""
    def __init__(self, path, seed=0):
        ck = torch.load(path, weights_only=False); self.kind = ck["kind"]
        self.m = ChunkMLP() if self.kind == "mlp" else DiffusionMLP(); self.m.load_state_dict(ck["state"]); self.m.eval()
        self.no, self.na = ck["no"], ck["na"]; g = torch.Generator().manual_seed(seed)
        self.x0 = torch.randn(1, H, ACT, generator=g); self.buf = []
    def reset(self): self.buf = []
    def __call__(self, ob):
        if not self.buf:
            o = torch.tensor(self.no.f(ob), dtype=torch.float32)[None]
            with torch.no_grad():
                y = self.m(o) if self.kind == "mlp" else self.m.sample(o, self.x0.clone())
            self.buf = list(self.na.b(y[0].double().numpy())[:EXEC])
        return self.buf.pop(0)
