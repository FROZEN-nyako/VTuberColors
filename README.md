# vcolors.jl

VTuber representative colors for Julia plotting.

`vcolors.jl` 是一个给 Julia 画图使用的 VTuber 代表色包。它把部分 VTuber 的代表色整理成 `Colors.Colorant`，可以直接传给 Makie.jl、Plots.jl 等绘图库，用来快速画出带有推し色、团体色或成员代表色的图。

目前数据覆盖：

- hololive 日本成员
- NIJISANJI 日本成员
- VSPO! 日本成员

每个 VTuber 的颜色、日文全名和调用时使用的称呼都记录在 [`data/colors.toml`](data/colors.toml)。调用名尽量使用社区里最常见、最自然的称呼，因此不一定是名字或姓氏。例如有些人会用名字、姓氏，有些会用昵称（均为罗马字写法）。想确认某个 VTuber 应该怎么调用时，直接在 [`data/colors.toml`](data/colors.toml) 里搜索全名即可找到对应条目。

## Installation

从 GitHub 安装：

```julia
using Pkg
Pkg.add(url="https://github.com/FROZEN-nyako/VTuberColors.jl")
```

从本地 checkout 开发安装：

```julia
using Pkg
Pkg.develop(path="/path/to/VTuberColors")
```

本地开发时：

```julia
using Pkg
Pkg.activate("/path/to/VTuberColors")
Pkg.instantiate()
Pkg.test()
```

## Quick Start

```julia
using vcolors

Aqua
Ririmu
Kokage
```

包会为 [`data/colors.toml`](data/colors.toml) 中的每个条目导出一个同名颜色常量。这些常量都是 `Colors.Colorant`，可以直接作为绘图颜色使用。

也可以用函数查询：

```julia
using vcolors

vtuber_color(:Ichigo)
vtuber_color("Ichigo")
vtuber_color("ichigo")

info = vtuber_info(:Alice)
info.name_ja
info.color
info.group
```

`vtuber_color(name)` 返回颜色；`vtuber_info(name)` 返回一个 named tuple，包含：

- `name_ja`: 日文全名
- `color`: 代表色
- `group`: 所属团体或分类标签，例如 `"hololive"`、`"nijisanji"`、`"vspo"`

查询接受 `String` 或 `Symbol`。字符串查询不区分大小写，例如 `"kazaki"` 和 `"Kazaki"` 等价。

## Naming

调用名来自 [`data/colors.toml`](data/colors.toml) 的表头：

```toml
[Amamya]
name_ja = "天宮こころ"
color = "#C5EDFF"
group = "nijisanji"
```

在 Julia 里可以这样使用：

```julia
Amamya
vtuber_color(:Amamya)
vtuber_color("Amamya")
```

如果不确定调用名，可以在 [`data/colors.toml`](data/colors.toml) 搜索 VTuber 的全名。例如搜索 `夢野あかり` 可以找到 `[Akarin]` 这个条目。

注意：当前查询接口按调用名查找，不直接按日文全名查找。

## Plots.jl Example

```julia
using Plots
using vcolors

x = range(-2, 2; length=401)

plot(x, x; color=Suzuna, linewidth=3, label="Suzuna")
plot!(x, x .^ 2; color=Berry, linewidth=3, label="Berry")
plot!(x, x .^ 3; color=Tamako, linewidth=3, label="Tamako")
```

更多完整示例见 [`examples/plot_curves.jl`](examples/plot_curves.jl)。

## Makie.jl Example

```julia
using CairoMakie
using vcolors

x = range(0, 2π; length=200)

fig = Figure()
ax = Axis(fig[1, 1]; xlabel="x", ylabel="y")

lines!(ax, x, sin.(x); color=Miko, linewidth=3, label="Miko")
lines!(ax, x, cos.(x); color=Pekora, linewidth=3, label="Pekora")

axislegend(ax)
fig
```

同样的颜色常量也可以用于 `GLMakie`、`WGLMakie` 等 Makie backend。

## Adding Colors

如果有想加入但目前没有收录的 VTuber，可以直接在 [`data/colors.toml`](data/colors.toml) 中新增条目：

```toml
[ExampleName]
name_ja = "日本語名"
color = "#RRGGBB"
group = "indie"
```

新增时请注意：

- 表头 `[ExampleName]` 就是 Julia 里的调用名和导出常量名。
- 调用名应以大写英文字母开头，只使用英文字母和数字。
- `color` 使用十六进制 `#RRGGBB`，建议使用大写 A-F。
- `group` 是非空字符串，建议使用简短、稳定的团体名或分类标签（个人势建议使用 `"indie"`）。
- 调用名优先选择社区最常见、最容易记的称呼。

修改后运行测试：

```julia
using Pkg
Pkg.test()
```

## Data Notes

颜色表主要参考各团体官方成员页，并结合社区资料交叉检查。不同来源有时会给出不同的颜色，例如主色、副色、官网背景色或为了可读性调整过的颜色；本包以 [`data/colors.toml`](data/colors.toml) 中记录的值为准。

主要参考来源：

- hololive official talent pages: <https://hololive.hololivepro.com/en/talents>
- NIJISANJI official talent pages: <https://www.nijisanji.jp/talents>
- VSPO! official member pages: <https://vspo.jp/member/>

辅助参考来源：

- hololive unofficial wiki: <https://seesaawiki.jp/hololivetv/>
- NIJISANJI Wiki*: <https://wikiwiki.jp/nijisanji/>
- VSPO! unofficial Wiki*: <https://wikiwiki.jp/vspo/>
- Moegirlpedia: <https://zh.moegirl.org.cn/>
- Virtual YouTuber Wiki: <https://virtualyoutuber.fandom.com/>
- OshiMark: <https://www.oshimark.com/>
