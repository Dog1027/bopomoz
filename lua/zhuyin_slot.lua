local kAccepted, kNoop = 1, 2

local INITIAL, MEDIAL, FINAL, TONE = 1, 2, 3, 4

local category = {}
for c in ("1qaz2wsxedcrfv5tgbyhn"):gmatch(".") do category[c] = INITIAL end
for c in ("ujm"):gmatch(".") do category[c] = MEDIAL end
for c in ("8ik,9ol.0p;/-"):gmatch(".") do category[c] = FINAL end
for c in (" 6347"):gmatch(".") do category[c] = TONE end

local valid_prefix = nil
do
  local ok, list = pcall(require, "zhuyin_valid")
  if ok and type(list) == "table" and #list > 0 then
    valid_prefix = {}
    for _, s in ipairs(list) do
      for k = 1, #s do valid_prefix[s:sub(1, k)] = true end
    end
  end
end

local function is_valid(syllable)
  return valid_prefix == nil or valid_prefix[syllable] == true
end

local function all_zhuyin(s)
  for c in s:gmatch(".") do
    if not category[c] then return false end
  end
  return true
end

local function last_tone(input, pos)
  local i = pos
  while i > 0 and category[input:sub(i, i)] ~= TONE do i = i - 1 end
  return i
end

local function processor(key, env)
  if key:release() or key:ctrl() or key:alt() then return kNoop end

  local code = key.keycode
  if code < 0x20 or code > 0x7e then return kNoop end
  local ch = string.char(code)
  local cat = category[ch]
  if not cat then return kNoop end

  local ctx = env.engine.context
  if ctx:get_option("ascii_mode") then return kNoop end

  local input = ctx.input
  if ctx.caret_pos ~= #input then return kNoop end
  if not all_zhuyin(input) then return kNoop end

  local i = last_tone(input, #input)
  local prefix, syllable = input:sub(1, i), input:sub(i + 1)

  if cat == TONE then
    if syllable == "" then
      if input == "" or ch == " " then return kNoop end
      local j = last_tone(input, i - 1)
      if not is_valid(input:sub(j + 1, i - 1) .. ch) then return kAccepted end
      ctx.input = input:sub(1, i - 1) .. ch
      return kAccepted
    end
    if not is_valid(syllable .. ch) then return kAccepted end
    return kNoop
  end

  local slots, last = {}, 0
  for c in syllable:gmatch(".") do
    local k = category[c]
    if slots[k] then return kNoop end
    slots[k] = c
    if k > last then last = k end
  end

  local append = not slots[cat] and cat > last
  slots[cat] = ch
  local new_syllable = (slots[INITIAL] or "") .. (slots[MEDIAL] or "") .. (slots[FINAL] or "")

  if not is_valid(new_syllable) then return kAccepted end

  if append then return kNoop end

  ctx.input = prefix .. new_syllable
  return kAccepted
end

return processor
