"""Plot the example exported by export_example.jl (mesh and σxx / σ̄xx).

    python3 scripts/plot_example.py   ->  docs/example.png
"""
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.tri as mtri
from matplotlib.colors import LinearSegmentedColormap

here = os.path.dirname(os.path.abspath(__file__))
data = os.path.join(here, "..", "data")
nodes = np.loadtxt(os.path.join(data, "example_nodes.csv"), delimiter=",")
elems = np.loadtxt(os.path.join(data, "example_elems.csv"), delimiter=",", dtype=int)
x, y, sxx = nodes[:, 0], nodes[:, 1], nodes[:, 2]
# split each 6-node triangle into 4 linear triangles for plotting
c = elems
tris = np.vstack([c[:, [0, 3, 5]], c[:, [3, 1, 4]], c[:, [5, 4, 2]], c[:, [3, 4, 5]]])
tri = mtri.Triangulation(x, y, tris)
corner = mtri.Triangulation(x, y, c[:, :3])

fig, axs = plt.subplots(1, 2, figsize=(10, 4.6), gridspec_kw=dict(wspace=0.08))
axs[0].triplot(corner, lw=0.25, color="#666666")
axs[0].set_title("Mesh (6-node triangles, refined at the holes)", loc="left", fontsize=10)
cmap = LinearSegmentedColormap.from_list("seq", ["#cce3fd", "#84b9f3", "#338ced", "#1b64be", "#0e3d7e"])
cmap_div = LinearSegmentedColormap.from_list("div", ["#257de0", "#efefef", "#ec4647"])
lim = np.percentile(np.abs(sxx - 1), 99.5)
tc = axs[1].tripcolor(tri, sxx, shading="gouraud", cmap=cmap_div, vmin=1 - lim, vmax=1 + lim)
axs[1].set_title("σxx / σ̄xx under uniaxial tension in x", loc="left", fontsize=10)
for ax in axs:
    ax.set_aspect("equal"); ax.set_xticks([]); ax.set_yticks([])
    for s in ax.spines.values(): s.set_visible(False)
cb = fig.colorbar(tc, ax=axs[1], fraction=0.046, pad=0.02)
cb.outline.set_visible(False)
fig.savefig(os.path.join(here, "..", "docs", "example.png"), dpi=170, bbox_inches="tight")
print("max σxx/σ̄xx:", sxx.max())
