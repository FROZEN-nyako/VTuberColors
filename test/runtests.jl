using Test
using TOML
using Colors
using vcolors

const DATA_PATH = joinpath(dirname(dirname(@__FILE__)), "data", "colors.toml")
const GROUPS_PATH = joinpath(dirname(dirname(@__FILE__)), "data", "groups.toml")
const COLORS_DATA = TOML.parsefile(DATA_PATH)
const GROUPS_DATA = TOML.parsefile(GROUPS_PATH)

@testset "colors.toml" begin
    @test !isempty(COLORS_DATA)
    for (identifier, metadata) in COLORS_DATA
        @test occursin(r"^[A-Z][A-Za-z0-9]*$", identifier)
        @test haskey(metadata, "agency")
        @test !haskey(metadata, "group")
        @test !isempty(metadata["agency"])
        @test occursin(r"^#[0-9A-F]{6}$", metadata["color"])
        @test parse(Colorant, metadata["color"]) isa Colorant
    end
end

@testset "groups.toml" begin
    @test !isempty(GROUPS_DATA)
    for (identifier, metadata) in GROUPS_DATA
        @test occursin(r"^[A-Z0-9][A-Za-z0-9]*$", identifier)
        @test haskey(metadata, "name")
        @test haskey(metadata, "members")
        @test haskey(metadata, "agency")
        @test !isempty(metadata["name"])
        @test !isempty(metadata["members"])
        @test !isempty(metadata["agency"])
        @test length(unique(metadata["members"])) == length(metadata["members"])
        if haskey(metadata, "aliases")
            @test !isempty(metadata["aliases"])
            for alias in metadata["aliases"]
                @test !isempty(alias)
            end
        end
        for member in metadata["members"]
            @test haskey(COLORS_DATA, member)
        end
    end
end

@testset "lookup" begin
    @test vtuber_color(:Marine) == vtuber_color("Marine")
    @test vtuber_color("marine") == vtuber_color(:Marine)
    @test vtuber_color(:Pekora) isa Colorant
    @test vtuber_color("Kuzuha") isa Colorant
    @test vtuber_color("司賀りこ") == vtuber_color(:Riko)
    @test vtuber_color(Symbol("司賀りこ")) == vtuber_color(:Riko)
    @test vtuber_info("司賀りこ").agency == "nijisanji"
    @test vtuber_info(:Pekora).name_ja == "兎田ぺこら"
    @test vtuber_info("kuzuha").agency == "nijisanji"
end

@testset "group lookup" begin
    @test group_members(:Sanbaka) == [:Ange, :Toko, :Lize]
    @test group_members("Sanbaka") == [:Ange, :Toko, :Lize]
    @test group_members("sanbaka") == [:Ange, :Toko, :Lize]
    @test group_members(:ChroNoiR) == [:Kanae, :Kuzuha]
    @test group_members("ROF-MAO") == [:Kagami, :Kenmochi, :Fuwa, :Kaida]
    @test group_members("FLOW GLOW") == [:Riona, :Niko, :Su, :Chihaya, :Vivi]
    @test group_members("VΔLZ") == [:Genzuki, :Nagao, :Kaida]
    @test group_members("いずれ菖蒲か杜若") == [:Riko, :Nana, :Kisara, :Momone, :Runrun]
    @test group_members(:Speciale) == [:Suzuna, :Berry, :Tamako, :Soma, :Trout]
    @test group_members("ロリ組") == [:Chihiro, :Alice, :Kazaki, :Ichigo]
    @test group_members("ポ三家") == [:Amamya, :Pute, :Eli]
    @test group_members(:Nornis) == [:Toko, :Chima]
    @test group_members("今宵、××と夢を見る。") == [:Nonoha, :Shino, :Mikaru, :Miku]
    @test group_members("よいゆめ") == [:Nonoha, :Shino, :Mikaru, :Miku]
    @test group_members(:IrisBlackGames) == [:Noah, :Hinano, :Ren]
    @test group_members(:CattleyaReginaGames) == [:Mimi, :Sena, :Lisa]

    @test group_colors(:Sanbaka) == [vtuber_color(:Ange), vtuber_color(:Toko), vtuber_color(:Lize)]
    @test group_colors("Sanbaka") == group_colors(:Sanbaka)
    @test group_colors(:ChroNoiR) == [vtuber_color(:Kanae), vtuber_color(:Kuzuha)]
    @test group_colors(:Ayakaki) == [
        vtuber_color(:Riko),
        vtuber_color(:Nana),
        vtuber_color(:Kisara),
        vtuber_color(:Momone),
        vtuber_color(:Runrun),
    ]

    for (identifier, metadata) in GROUPS_DATA
        members = Symbol.(metadata["members"])
        colors = [vtuber_color(member) for member in members]
        @test group_members(Symbol(identifier)) == members
        @test group_members(identifier) == members
        @test group_members(metadata["name"]) == members
        @test group_colors(Symbol(identifier)) == colors
        @test group_colors(identifier) == colors
        @test group_colors(metadata["name"]) == colors
        for alias in get(metadata, "aliases", String[])
            @test group_members(alias) == members
            @test group_colors(alias) == colors
        end
    end
end

@testset "exported constants" begin
    for (identifier, metadata) in COLORS_DATA
        key = Symbol(identifier)
        name_key = Symbol(metadata["name_ja"])
        @test isdefined(vcolors, key)
        @test getfield(vcolors, key) == vtuber_color(key)
        @test isdefined(vcolors, name_key)
        @test getfield(vcolors, name_key) == vtuber_color(key)
    end
    @test Marine == vtuber_color(:Marine)
    @test Suisei == vtuber_color(:Suisei)
    @test 司賀りこ == vtuber_color(:Riko)
    @test getfield(vcolors, Symbol("アンジュ・カトリーナ")) == vtuber_color(:Ange)
end
