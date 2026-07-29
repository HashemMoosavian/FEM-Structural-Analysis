# Examples

Each subfolder is a self-contained example: its own input data plus a
`run_example.jl` script that calls into the `TrussFEA` package.

- [`72_bar_truss/`](72_bar_truss) — modal analysis of the classic 72-bar
  space truss benchmark.
- [`72_bar_truss_static_load/`](72_bar_truss_static_load) — static
  displacement of the same truss under a downward point load at each of
  the four free top nodes.

## Adding a new example

1. Create a new folder, e.g. `examples/my_truss/`.
2. Add your input file under `examples/my_truss/data/`.
3. Copy `72_bar_truss/run_example.jl` as a starting point and point it at
   your data file.
4. Run it from the repo root:

   ```bash
   julia examples/my_truss/run_example.jl
   ```
