module vcolors

using Colors
using TOML

export vtuber_color, vtuber_info

const VTUBER_COLORS = Dict{Symbol,Colorant}()
const VTUBER_INFO = Dict{Symbol,NamedTuple}()
const VTUBER_INDEX = Dict{String,Symbol}()

const _VALID_GROUPS = Set(["hololive", "nijisanji", "vspo"])
const _HEX_RE = r"^#[0-9A-Fa-f]{6}$"

_data_path() = normpath(joinpath(@__DIR__, "..", "data", "colors.toml"))

function _lookup_key(name::Union{String,Symbol})
    raw = String(name)
    key = get(VTUBER_INDEX, lowercase(raw), nothing)
    key === nothing && throw(ArgumentError("unknown VTuber color: $raw"))
    return key
end

function _load_colors!()
    empty!(VTUBER_COLORS)
    empty!(VTUBER_INFO)
    empty!(VTUBER_INDEX)

    data = TOML.parsefile(_data_path())
    for (identifier, metadata) in data
        key = Symbol(identifier)
        group = String(metadata["group"])
        color_hex = uppercase(String(metadata["color"]))

        group in _VALID_GROUPS || throw(ArgumentError("invalid group for $identifier: $group"))
        occursin(_HEX_RE, color_hex) || throw(ArgumentError("invalid color for $identifier: $color_hex"))

        color = parse(Colorant, color_hex)
        info = (
            name_ja = String(metadata["name_ja"]),
            color = color,
            group = group,
        )

        VTUBER_COLORS[key] = color
        VTUBER_INFO[key] = info
        VTUBER_INDEX[lowercase(identifier)] = key
    end

    for (key, color) in VTUBER_COLORS
        @eval const $(key) = $color
        @eval export $(key)
    end
    return nothing
end

_load_colors!()

"""
    vtuber_color(name)

Return the `Colorant` associated with a VTuber identifier.

`name` may be a `String` or `Symbol`; string lookup is case-insensitive.
"""
vtuber_color(name::Union{String,Symbol}) = VTUBER_COLORS[_lookup_key(name)]

"""
    vtuber_info(name)

Return metadata for a VTuber as a named tuple containing `name_ja`, `color`, and `group`.
"""
vtuber_info(name::Union{String,Symbol}) = VTUBER_INFO[_lookup_key(name)]

end
