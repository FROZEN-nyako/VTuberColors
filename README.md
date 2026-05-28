# vcolors.jl

Named plotting colors for VTubers.

```julia
using vcolors

vtuber_color(:Marine)
vtuber_color("Kuzuha")
vtuber_color("marine")
vtuber_info(:Pekora)
```

The package exports one `Colors.Colorant` constant per entry in
[`data/colors.toml`](data/colors.toml), for example `Pekora`, `Suisei`,
`Marine`, `Kuzuha`, `Kanae`, and `Salome`.

## Installation

From a local checkout:

```julia
using Pkg
Pkg.develop(path="/path/to/VTuberColors")
```

From GitHub:

```julia
using Pkg
Pkg.add(url="https://github.com/FROZEN-nyako/VTuberColors.jl")
```

For local development:

```julia
using Pkg
Pkg.activate("/path/to/VTuberColors")
Pkg.instantiate()
Pkg.test()
```

## Usage

```julia
using vcolors

Pekora
vtuber_color(:Pekora)
vtuber_color("pekora")

info = vtuber_info(:Suisei)
info.name_ja
info.color
info.group
```

Lookup accepts `String` and `Symbol` names and is case-insensitive for strings.
Japanese-name lookup is intentionally not implemented yet.

## Color Sources

The color table in [`data/colors.toml`](data/colors.toml) was checked against
public reference pages.

Primary official references:

- hololive official talent pages: <https://hololive.hololivepro.com/en/talents>
- NIJISANJI official talent pages: <https://www.nijisanji.jp/talents>
- VSPO! official member pages: <https://vspo.jp/member/>

Non-official references used for cross-checking names and color codes:

- hololive unofficial wiki: <https://seesaawiki.jp/hololivetv/>
- NIJISANJI Wiki*: <https://wikiwiki.jp/nijisanji/>
- VSPO! unofficial Wiki*: <https://wikiwiki.jp/vspo/>
- Moegirlpedia: <https://zh.moegirl.org.cn/>
- Virtual YouTuber Wiki: <https://virtualyoutuber.fandom.com/>
- OshiMark: <https://www.oshimark.com/>

Some sources list more than one color for the same talent, such as main colors, sub colors, official-page background colors, or colors adjusted for visibility.
When sources differ, the package keeps the value selected in [`data/colors.toml`](data/colors.toml).

## Makie

```julia
using CairoMakie
using vcolors

x = 1:100
y = sin.(x ./ 10)

fig = Figure()
ax = Axis(fig[1, 1])
lines!(ax, x, y, color=Pekora, linewidth=3)
scatter!(ax, x, cos.(x ./ 10), color=Suisei)
fig
```

The same constants work with `GLMakie`.

## Plots.jl

```julia
using Plots
using vcolors

x = 1:100
plot(x, sin.(x ./ 10), color=Marine, linewidth=3, label="Marine")
scatter!(x, cos.(x ./ 10), color=Kuzuha, label="Kuzuha")
```