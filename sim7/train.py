import numpy as np, torch, glob, sys, time, policy as P
torch.set_num_threads(2); torch.manual_seed(0)
kind = sys.argv[1]; steps = int(sys.argv[2])
O, A = [], []
for f in sorted(glob.glob("demos_*.npz")):
    z = np.load(f); n = len([k for k in z.files if k[0] == "o"])
    for i in range(n): O.append(z[f"o{i}"]); A.append(z[f"a{i}"])
print("demos", len(O), "steps", sum(len(a) for a in A))
no = P.Norm(np.concatenate(O)); na = P.Norm(np.concatenate(A))
X, Y = [], []
for o, a in zip(O, A):
    ap = np.concatenate([a, np.repeat(a[-1:], P.H, 0)])          # pad the end with the last action
    for t in range(len(o)): X.append(no.f(o[t])); Y.append(na.f(ap[t:t+P.H]))
X = torch.tensor(np.array(X), dtype=torch.float32); Y = torch.tensor(np.array(Y), dtype=torch.float32)
m = P.ChunkMLP() if kind == "mlp" else P.DiffusionMLP()
opt = torch.optim.AdamW(m.parameters(), 1e-4 if kind == "diff" else 3e-4, weight_decay=1e-6)
sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, steps); t0 = time.time()
for it in range(steps):
    idx = torch.randint(0, len(X), (256,))
    loss = ((m(X[idx]) - Y[idx])**2).mean() if kind == "mlp" else m.loss(X[idx], Y[idx])
    opt.zero_grad(); loss.backward(); opt.step(); sched.step()
    if it % 2000 == 0: print(it, float(loss), f"{time.time()-t0:.0f}s", flush=True)
torch.save(dict(kind=kind, state=m.state_dict(), no=no, na=na), f"policy_{kind}.pt"); print("saved")
