vim9script
# hz_ja.vim (Vim9script port, no s:, no <SID>)
# Convert characters between HANKAKU and ZENKAKU
# Ported for Vim 9.x
# Original: MURAOKA Taro (2006)

if exists('g:plugin_hz_ja_disable') && g:plugin_hz_ja_disable
  finish
endif
if !has('multi_byte')
  finish
endif

# ---- script-local state ----
var inited = v:false

var MATCH_CHARACTER = ''
var MATCH_HANKAKU   = ''

var ZEN_ASCII = ''
var ZEN_KANA  = ''
var HAN_ASCII = ''
var HAN_KANA  = ''

var MX_HAN_ALL = ''
var MX_ZEN_ALL = ''
var MX_HAN_ASCII = ''
var MX_ZEN_ASCII = ''
var MX_HAN_KANA = ''
var MX_ZEN_KANA = ''
var MX_HAN_EISU = ''
var MX_ZEN_EISU = ''
var MX_HAN_KIGOU = ''
var MX_ZEN_KIGOU = ''

var TABLE_H2Z = ''
var TABLE_Z2H = ''

def Init()
  if inited | return | endif
  inited = v:true

  MATCH_CHARACTER = '\%([ｳｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾊﾋﾌﾍﾎ]ﾞ\|[ﾊﾋﾌﾍﾎ]ﾟ\|.\)'
  MATCH_HANKAKU   = '\%([ｳｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾊﾋﾌﾍﾎ]ﾞ\|[ﾊﾋﾌﾍﾎ]ﾟ\|[ -~｡｢｣､ｦｧｨｩｪｫｬｭｮｯｰｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜﾝﾞﾟ]\)'

  ZEN_ASCII = '　！”＃＄％＆’（）＊＋，－．／０１２３４５６７８９：；＜＝＞？＠ＡＢＣＤＥＦＧＨＩＪＫＬＭＮＯＰＱＲＳＴＵＶＷＸＹＺ［￥］＾＿‘ａｂｃｄｅｆｇｈｉｊｋｌｍｎｏｐｑｒｓｔｕｖｗｘｙｚ｛｜｝～'
  ZEN_KANA  = '。「」、ヲァィゥェォャュョッーアイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワン゛゜ヴガギグゲゴザジズゼゾダヂヅデドバビブベボパピプペポ'
  HAN_ASCII = " !\"#$%&'()*+,\\-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\\\\\]^_`abcdefghijklmnopqrstuvwxyz{|}~"
  HAN_KANA  = '｡｢｣､ｦｧｨｩｪｫｬｭｮｯｰｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜﾝﾞﾟ'

  MX_HAN_ALL    = '[' .. ZEN_ASCII .. ZEN_KANA .. ']\\+'
  MX_ZEN_ALL    = '[' .. HAN_ASCII .. HAN_KANA .. ']\\+'
  MX_HAN_ASCII  = '[' .. ZEN_ASCII .. ']\\+'
  MX_ZEN_ASCII  = '[' .. HAN_ASCII .. ']\\+'
  MX_HAN_KANA   = '[' .. ZEN_KANA  .. ']\\+'
  MX_ZEN_KANA   = '[' .. HAN_KANA  .. ']\\+'
  MX_HAN_EISU   = '[０-９Ａ-Ｚａ-ｚ]\\+'
  MX_ZEN_EISU   = '[0-9A-Za-z]\\+'
  MX_HAN_KIGOU  = '[！”＃＄％＆’（）＊＋，－．／：；＜＝＞？＠［￥］＾＿‘｛｜｝～]\\+'
  MX_ZEN_KIGOU  = "[!\"#$%&'()*+,\\-./:;<=>?@[\\\\\\]^_`{|}~]\\+"

  var tmp = ''
  tmp ..= " 　!！\"”#＃$＄%％&＆'’(（)）*＊+＋,，-－.．/／"
  tmp ..= '0０1１2２3３4４5５6６7７8８9９:：;；<＜=＝>＞?？'
  tmp ..= '@＠AＡBＢCＣDＤEＥFＦGＧHＨIＩJＪKＫLＬMＭNＮOＯ'
  tmp ..= 'PＰQＱRＲSＳTＴUＵVＶWＷXＸYＹZＺ[［\￥]］^＾_＿'
  tmp ..= '`‘aａbｂcｃdｄeｅfｆgｇhｈiｉjｊkｋlｌmｍnｎoｏ'
  tmp ..= 'pｐqｑrｒsｓtｔuｕvｖwｗxｘyｙzｚ{｛|｜}｝~～'
  tmp ..= '｡。｢「｣」､、ｦヲｧァｨィｩゥｪェｫォｬャｭュｮョｯッ'
  tmp ..= 'ｰーｱアｲイｳウｴエｵオｶカｷキｸクｹケｺコｻサｼシｽスｾセｿソ'
  tmp ..= 'ﾀタﾁチﾂツﾃテﾄトﾅナﾆニﾇヌﾈネﾉノﾊハﾋヒﾌフﾍヘﾎホﾏマ'
  tmp ..= 'ﾐミﾑムﾒメﾓモﾔヤﾕユﾖヨﾗラﾘリﾙルﾚレﾛロﾜワﾝンﾞ゛ﾟ゜'
  tmp ..= 'ｳﾞヴｶﾞガｷﾞギｸﾞグｹﾞゲｺﾞゴｻﾞザｼﾞジｽﾞズｾﾞゼｿﾞゾ'
  tmp ..= 'ﾀﾞダﾁﾞヂﾂﾞヅﾃﾞデﾄﾞドﾊﾞバﾋﾞビﾌﾞブﾍﾞベﾎﾞボ'
  tmp ..= 'ﾊﾟパﾋﾟピﾌﾟプﾍﾟペﾎﾟポ'
  TABLE_H2Z = tmp

  TABLE_Z2H = ''
  var cur = 0
  const mx = '^\(' .. MATCH_HANKAKU .. '\)\(.\)'
  const endcol = strlen(TABLE_H2Z)
  while cur < endcol
    var pair = matchstr(TABLE_H2Z, mx, cur)
    if pair == '' | break | endif
    TABLE_Z2H ..= substitute(pair, mx, '\2\1', '')
    cur += strlen(pair)
  endwhile
enddef

def IsHankaku(ch: string): bool
  return ch =~ '^' .. MATCH_HANKAKU .. '$'
enddef

def ZenkakuChar(ch: string): string
  if IsHankaku(ch)
    var pos = matchend(TABLE_H2Z, '\V\C' .. escape(ch, '\'))
    if pos >= 0
      return matchstr(TABLE_H2Z, '.', pos)
    endif
  endif
  return ch
enddef

def HankakuChar(ch: string): string
  if !IsHankaku(ch)
    var pos = matchend(TABLE_Z2H, '\V\C' .. escape(ch, '\'))
    if pos >= 0
      return matchstr(TABLE_Z2H, MATCH_HANKAKU, pos)
    endif
  endif
  return ch
enddef

def ToggleChar(ch: string): string
  return IsHankaku(ch) ? ZenkakuChar(ch) : HankakuChar(ch)
enddef

def Eligible(ch: string, target: string, mode: string): bool
  if target ==# 'han_all'     | return !IsHankaku(ch)      | endif
  if target ==# 'zen_all'     | return IsHankaku(ch)       | endif
  if target ==# 'han_ascii'   | return ch =~ '\v^[' .. ZEN_ASCII .. ']$' | endif
  if target ==# 'zen_ascii'   | return ch =~ '\v^[' .. HAN_ASCII .. ']$' | endif
  if target ==# 'han_kana'    | return ch =~ '\v^[' .. ZEN_KANA  .. ']$' | endif
  if target ==# 'zen_kana'    | return ch =~ '\v^[' .. HAN_KANA  .. ']$' | endif
  if target ==# 'han_eisu'    | return ch =~ '\v^[０-９Ａ-Ｚａ-ｚ]$'     | endif
  if target ==# 'zen_eisu'    | return ch =~ '\v^[0-9A-Za-z]$'            | endif
  if target ==# 'han_kigou'   | return ch =~ '\v^[' .. '！”＃＄％＆’（）＊＋，－．／：；＜＝＞？＠［￥］＾＿‘｛｜｝～' .. ']$' | endif
  if target ==# 'zen_kigou'   | return ch =~ '\v^[' .. "!\"#$%&'()*+,\\-./:;<=>?@[\\\\\\]^_`{|}~" .. ']$' | endif
  return false
enddef

def ConvertLine(line: string, startcol: number, endcol: number, mode: string, target: string): string
  var e = (endcol > 0 && endcol < strlen(line)) ? endcol : strlen(line)
  var sidx = startcol > 0 ? startcol - 1 : 0
  var cur = sidx
  var out = ''
  while cur < e
    var unit = matchstr(line, MATCH_CHARACTER, cur)
    if unit == '' | break | endif
    var newch = unit
    if mode ==# 'Toggle'
      newch = ToggleChar(unit)
    else
      var toHan = (mode ==# 'Hankaku')
      if Eligible(unit, target, mode)
        newch = toHan ? HankakuChar(unit) : ZenkakuChar(unit)
      endif
    endif
    out ..= newch
    cur += strlen(unit)
  endwhile
  return strpart(line, 0, sidx) .. out .. strpart(line, cur)
enddef

# -------- Public API (same names) --------
def ToHankaku(str: string): string
  Init()
  return ConvertLine(str, 0, 0, 'Hankaku', 'han_all')
enddef

def ToZenkaku(str: string): string
  Init()
  return ConvertLine(str, 0, 0, 'Zenkaku', 'zen_all')
enddef

def HzjaConvert(str: string, target: string): string
  Init()
  var mode = (target =~? '^han_') ? 'Hankaku' : 'Zenkaku'
  return ConvertLine(str, 0, 0, mode, target)
enddef

# -------- Range helpers (global so mappings/commands can call) --------
def g:ToggleLineWise(op: string, l1: number, l2: number)
  Init()
  for l in range(l1, l2)
    setline(l, ConvertLine(getline(l), 0, 0, op, op ==# 'Hankaku' ? 'han_all' : (op ==# 'Zenkaku' ? 'zen_all' : '')))
  endfor
enddef

def g:HzjaConvertRange(target: string, l1: number, l2: number)
  Init()
  var mode = (target =~? '^han_') ? 'Hankaku' : 'Zenkaku'
  for l in range(l1, l2)
    setline(l, ConvertLine(getline(l), 0, 0, mode, target))
  endfor
enddef

def g:HzjaConvertVisual(target: string)
  Init()
  const l1 = line("'<")
  const l2 = line("'>")
  const c1 = col("'<")
  const c2 = col("'>")

  if l1 == l2
    # 同一行の部分選択
    var lineText = getline(l1)
    var left  = strpart(lineText, 0, c1 - 1)
    # 修正：+1 を削除して正確な範囲にする
    var mid   = strpart(lineText, c1 - 1, c2 - c1)
    var right = strpart(lineText, c2 - 1)
    var mode = (target =~? '^han_') ? 'Hankaku' : 'Zenkaku'
    var converted = ConvertLine(mid, 0, 0, mode, target)
    call setline(l1, left .. converted .. right)
  else
    # 複数行選択時は従来どおり
    g:HzjaConvertRange(target, l1, l2)
  endif
enddef

def g:HzjaConvertComplete(arglead: string, cmdline: string, curpos: number): string
  return join([
    'han_all','zen_all','han_ascii','zen_ascii','han_kana','zen_kana',
    'han_eisu','zen_eisu','han_kigou','zen_kigou'
  ], "\n")
enddef

# -------- Commands --------
command! -nargs=0 -range Hankaku  call g:ToggleLineWise('Hankaku', <line1>, <line2>)
command! -nargs=0 -range Zenkaku  call g:ToggleLineWise('Zenkaku', <line1>, <line2>)
command! -nargs=0 -range ToggleHZ call g:ToggleLineWise('Toggle',  <line1>, <line2>)
command! -nargs=1 -range -complete=custom,g:HzjaConvertComplete HzjaConvert call g:HzjaConvertRange(<q-args>, <line1>, <line2>)

# -------- Visual mappings --------
vnoremap <silent> gHL :<C-u>call g:HzjaConvertVisual('han_all')<CR>
vnoremap <silent> gZL :<C-u>call g:HzjaConvertVisual('zen_all')<CR>
vnoremap <silent> gHA :<C-u>call g:HzjaConvertVisual('han_ascii')<CR>
vnoremap <silent> gZA :<C-u>call g:HzjaConvertVisual('zen_ascii')<CR>
vnoremap <silent> gHM :<C-u>call g:HzjaConvertVisual('han_kigou')<CR>
vnoremap <silent> gZM :<C-u>call g:HzjaConvertVisual('zen_kigou')<CR>
vnoremap <silent> gHW :<C-u>call g:HzjaConvertVisual('han_eisu')<CR>
vnoremap <silent> gZW :<C-u>call g:HzjaConvertVisual('zen_eisu')<CR>
vnoremap <silent> gHJ :<C-u>call g:HzjaConvertVisual('han_kana')<CR>
vnoremap <silent> gZJ :<C-u>call g:HzjaConvertVisual('zen_kana')<CR>
vnoremap <silent> gHH :<C-u>call g:HzjaConvertVisual('han_ascii')<CR>
vnoremap <silent> gZZ :<C-u>call g:HzjaConvertVisual('zen_kana')<CR>
