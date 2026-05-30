module vcolors

using Colors
using TOML

export vtuber_color, vtuber_info, group_members, group_colors

const VTUBER_COLORS = Dict{Symbol,Colorant}()
const VTUBER_INFO = Dict{Symbol,NamedTuple}()
const VTUBER_INDEX = Dict{String,Symbol}()
const GROUP_MEMBERS = Dict{Symbol,Vector{Symbol}}()
const GROUP_INFO = Dict{Symbol,NamedTuple}()
const GROUP_INDEX = Dict{String,Symbol}()
const _HEX_RE = r"^#[0-9A-Fa-f]{6}$"
const _COLORS_PATH = normpath(joinpath(@__DIR__, "..", "data", "colors.toml"))
const _GROUPS_PATH = normpath(joinpath(@__DIR__, "..", "data", "groups.toml"))

_data_path() = _COLORS_PATH
_groups_path() = _GROUPS_PATH

function _lookup_key(name::Union{String,Symbol})
    raw = String(name)
    key = get(VTUBER_INDEX, lowercase(raw), nothing)
    key === nothing && throw(ArgumentError("unknown VTuber color: $raw"))
    return key
end

function _register_vtuber_index!(index_key::String, key::Symbol)
    isempty(index_key) && return nothing
    existing = get(VTUBER_INDEX, index_key, nothing)
    existing !== nothing && existing != key &&
        throw(ArgumentError("VTuber lookup collision: $index_key"))
    VTUBER_INDEX[index_key] = key
    return nothing
end

_group_index_key(name::Union{String,Symbol}) = lowercase(String(name))
_normalized_group_index_key(name::Union{String,Symbol}) =
    lowercase(replace(String(name), r"[^A-Za-z0-9]" => ""))

function _register_group_index!(index_key::String, key::Symbol)
    isempty(index_key) && return nothing
    existing = get(GROUP_INDEX, index_key, nothing)
    existing !== nothing && existing != key &&
        throw(ArgumentError("group lookup collision: $index_key"))
    GROUP_INDEX[index_key] = key
    return nothing
end

function _lookup_group_key(name::Union{String,Symbol})
    raw = String(name)
    key = get(GROUP_INDEX, _group_index_key(raw), nothing)
    key === nothing && (key = get(GROUP_INDEX, _normalized_group_index_key(raw), nothing))
    key === nothing && throw(ArgumentError("unknown VTuber group: $raw"))
    return key
end

function _load_colors!()
    empty!(VTUBER_COLORS)
    empty!(VTUBER_INFO)
    empty!(VTUBER_INDEX)

    data = TOML.parsefile(_data_path())
    for (identifier, metadata) in data
        key = Symbol(identifier)
        name_ja = String(metadata["name_ja"])
        agency = String(metadata["agency"])
        color_hex = uppercase(String(metadata["color"]))

        occursin(_HEX_RE, color_hex) || throw(ArgumentError("invalid color for $identifier: $color_hex"))

        color = parse(Colorant, color_hex)
        info = (
            name_ja = name_ja,
            color = color,
            agency = agency,
        )

        VTUBER_COLORS[key] = color
        VTUBER_INFO[key] = info
        _register_vtuber_index!(lowercase(identifier), key)
        _register_vtuber_index!(lowercase(name_ja), key)
    end

    for (key, color) in VTUBER_COLORS
        @eval const $(key) = $color
        @eval export $(key)
    end
    for (key, info) in VTUBER_INFO
        name_key = Symbol(info.name_ja)
        name_key == key && continue
        color = VTUBER_COLORS[key]
        @eval const $(name_key) = $color
        @eval export $(name_key)
    end
    return nothing
end

function _load_groups!()
    empty!(GROUP_MEMBERS)
    empty!(GROUP_INFO)
    empty!(GROUP_INDEX)

    data = TOML.parsefile(_groups_path())
    for (identifier, metadata) in data
        key = Symbol(identifier)
        name = String(metadata["name"])
        members = [_lookup_key(member) for member in metadata["members"]]
        agency = String(metadata["agency"])

        isempty(name) && throw(ArgumentError("empty name for group $identifier"))
        isempty(members) && throw(ArgumentError("empty member list for group $identifier"))
        length(unique(members)) == length(members) ||
            throw(ArgumentError("duplicate member in group $identifier"))
        isempty(agency) && throw(ArgumentError("empty agency for group $identifier"))

        GROUP_MEMBERS[key] = members
        GROUP_INFO[key] = (name = name, members = members, agency = agency)
        _register_group_index!(_group_index_key(identifier), key)
        _register_group_index!(_normalized_group_index_key(identifier), key)
        _register_group_index!(_group_index_key(name), key)
        _register_group_index!(_normalized_group_index_key(name), key)
        for alias in get(metadata, "aliases", String[])
            _register_group_index!(_group_index_key(alias), key)
            _register_group_index!(_normalized_group_index_key(alias), key)
        end
    end
    return nothing
end

include_dependency(_data_path())
include_dependency(_groups_path())
_load_colors!()
_load_groups!()

"""
    vtuber_color(name)

Return the `Colorant` associated with a VTuber identifier.

`name` may be a `String` or `Symbol`; string lookup is case-insensitive.
Japanese names from `colors.toml` are also accepted.
"""
vtuber_color(name::Union{String,Symbol}) = VTUBER_COLORS[_lookup_key(name)]

"""
    vtuber_info(name)

Return metadata for a VTuber as a named tuple containing `name_ja`, `color`, and `agency`.
"""
vtuber_info(name::Union{String,Symbol}) = VTUBER_INFO[_lookup_key(name)]

"""
    group_members(name)

Return the ordered VTuber identifiers for a VTuber group.

`name` may be a `String` or `Symbol`; string lookup is case-insensitive.
Punctuation and spaces in group names are ignored during lookup.
"""
group_members(name::Union{String,Symbol}) = copy(GROUP_MEMBERS[_lookup_group_key(name)])

"""
    group_colors(name)

Return the ordered `Colorant` values for a VTuber group.

Colors are resolved dynamically from the individual VTuber color database.
"""
group_colors(name::Union{String,Symbol}) = [vtuber_color(member) for member in group_members(name)]

end
