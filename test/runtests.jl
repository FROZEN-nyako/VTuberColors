using Test
using TOML
using Colors
using vcolors

const DATA_PATH = joinpath(dirname(dirname(@__FILE__)), "data", "colors.toml")
const COLORS_DATA = TOML.parsefile(DATA_PATH)

@testset "colors.toml" begin
    @test !isempty(COLORS_DATA)
    for (identifier, metadata) in COLORS_DATA
        @test occursin(r"^[A-Z][A-Za-z0-9]*$", identifier)
        @test metadata["group"] in ("hololive", "nijisanji", "vspo")
        @test occursin(r"^#[0-9A-F]{6}$", metadata["color"])
        @test parse(Colorant, metadata["color"]) isa Colorant
    end
end

@testset "lookup" begin
    @test vtuber_color(:Marine) == vtuber_color("Marine")
    @test vtuber_color("marine") == vtuber_color(:Marine)
    @test vtuber_color(:Pekora) isa Colorant
    @test vtuber_color("Kuzuha") isa Colorant
    @test vtuber_info(:Pekora).name_ja == "兎田ぺこら"
    @test vtuber_info("kuzuha").group == "nijisanji"
end

@testset "exported constants" begin
    for identifier in keys(COLORS_DATA)
        key = Symbol(identifier)
        @test isdefined(vcolors, key)
        @test getfield(vcolors, key) == vtuber_color(key)
    end
    @test Marine == vtuber_color(:Marine)
    @test Suisei == vtuber_color(:Suisei)
end
