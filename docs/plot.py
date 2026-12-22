# Draws docs/waveform.png from results/waveform.vcd (needs matplotlib)
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
names=["reset","enable","input_a","input_b","output_y"]
ids,tr,t={},{n:[] for n in names},0
for l in open("results/waveform.vcd"):
    p=l.split()
    if not p: continue
    if p[0]=="$var" and p[4] in names: ids.setdefault(p[3],[]).append(p[4])
    elif l[0]=="#": t=int(l[1:])/1000
    elif l[0] in "01" and l[1:].strip() in ids:
        for n in set(ids[l[1:].strip()]): tr[n].append((t,int(l[0])))
fig,ax=plt.subplots(5,1,figsize=(10,6),sharex=True)
for a,n in zip(ax,names):
    x,y=zip(*tr[n]); a.step(x+(160,),y+(y[-1],),where="post",color="C3" if n=="output_y" else "C0")
    a.set_ylim(-.2,1.2); a.set_yticks([0,1]); a.set_ylabel(n,rotation=0,ha="right")
ax[-1].set_xticks(range(0,161,10)); ax[-1].set_xlabel("time (ns): T01 to T16, 10 ns each")
ax[0].set_title("digital_controller simulation (plotted from VCD)")
plt.tight_layout(); plt.savefig("docs/waveform.png",dpi=140)
