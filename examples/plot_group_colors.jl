using Plots
using vcolors

x = range(0, 2π; length = 401)
members = group_members(:Ayakaki)
colors = group_colors(:Ayakaki)
phases = range(0, 2π; length = length(members) + 1)[1:end-1]

plt = plot(
    xlabel = "x",
    ylabel = "y",
    title = "Ayakaki group colors",
    legend = :topright,
)

for (member, color, phase) in zip(members, colors, phases)
    plot!(
        plt,
        x,
        sin.(x .+ phase);
        label = String(member),
        color = color,
        linewidth = 3,
    )
end

savefig(plt, "ayakaki_group_colors.png")
display(plt)

println("Saved plot to ayakaki_group_colors.png")
