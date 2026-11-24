std = 'lua51'

quiet = 1 -- suppress report output for files without warnings
max_line_length = false
unused_secondaries = false -- e.g. local name, _, itemLevel = GetItemInfo(...)

-- see https://luacheck.readthedocs.io/en/stable/warnings.html#list-of-warnings
exclude_files = {
    'libs/**',
}

ignore = {
    '212', -- unused argument (callback signatures)
    '432/self', -- shadowing upvalue argument self (nested methods)
}

-- globals the addon is allowed to set or mutate
globals = {
    'TaintedCharacterDB', -- Tainted's per-character saved variable (written on Apply)
}

-- WoW API and FrameXML; add entries as the addon uses them
read_globals = {
    'Tainted',
    'CreateFrame',
    'Mixin',
}
