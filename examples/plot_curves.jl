using Pkg

Pkg.develop(path=joinpath(homedir(), ".julia", "dev", "VTuberColors"))

Pkg.instantiate()

using Plots
using vcolors

x = range(-2, 2; length = 401)

plt = plot(
    x,
    x;
    label = "x",
    color = Amamya,
    linewidth = 3,
    xlabel = "x",
    ylabel = "y",
    title = "vcolors example",
    legend = :topleft,
)

plot!(plt, x, x .^ 2; label = "x^2", color = Aqua, linewidth = 3)
plot!(plt, x, x .^ 3; label = "x^3", color = Toko, linewidth = 3)

savefig(plt, "vcolors_curves.png")
display(plt)

println("Saved plot to vcolors_curves.png")