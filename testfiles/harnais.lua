-- Harnais de tests du style sciencespo pour l3build (chargé par build.lua).
--
-- rewrite : réduit le .log brut d'un test aux seules lignes utiles :
--   == id | description         début d'un cas (\CAS)
--   @ecart P-xx                 écart connu (\ECART)
--   @adecider question          attendu non tranché (\ADECIDER)
--   @hors T-xx                  hors périmètre (\HORSPERIMETRE) : non comparé,
--                               mais une erreur fait échouer le cas
--   note N: <rendu>             note vérifiée (\VERIFIER)
--   texte: <rendu>              texte vérifié (\VERIFIERTEXTE)
--   erreur: <message>           erreur TeX ou citation indéfinie
-- Le rendu est le contenu de la boîte, en une ligne : <i>…</i> italique,
-- <sc>…</sc> petites capitales, <b>…</b> gras, <sup>…</sup> exposant,
-- <tt>…</tt> chasse fixe (URL) ;
-- espace sécable « », insécable « ~ », fine insécable « \, », fine
-- sécable « \: » (rare : une fine devrait être insécable). Des espaces
-- consécutives dont la largeur cumulée dépasse 0,55 em (une espace et demie)
-- sont rendues doublées (« ␣␣ », « ~~ ») : défaut visible.
--
-- compare : compare le .log réduit au .tlg (écrit à la main) cas par cas.
-- Variable d'environnement SCPO_ECARTS (décision T-11) :
--   echec (défaut) : les écarts connus font échouer la suite (CI rouge tant
--                    qu'il en reste) ;
--   tolerer        : seuls les régressions, XPASS et erreurs font échouer
--                    (make ctan, make check ECARTS=tolerer).
-- Conventions complètes : testfiles/README.md.

local harnais = {}

local ZWSP = "\226\128\139" -- U+200B, ajouté après les petites capitales

------------------------------------------------------------------------------
-- Rendu d'une boîte montrée par \showbox
------------------------------------------------------------------------------

-- Nœuds sans rendu visible dans la ligne : ignorés
local IGNORES = {
  "^\\special", "^\\write", "^\\math", "^\\localpar",
  "^\\pdfcolorstack", "^\\pdf", "^\\XeTeX", "^\\openout",
  "^\\closeout", "^\\vbox", "^\\discretionary", "^\\setlanguage",
}

-- Nœuds dont le contenu (lignes plus profondes) n'est pas dans la ligne :
-- texte d'une note mise dans une boîte (\insert), \mark, \vadjust
local SKIP_CHILDREN = { "^\\insert", "^\\mark", "^\\vadjust" }

local function matches(content, patterns)
  for _, p in ipairs(patterns) do
    if content:match(p) then return true end
  end
  return false
end

local function ignored(content) return matches(content, IGNORES) end

-- Style d'une police NFSS « \TU/lmr/m/it/8 » : ensemble de balises
local function font_style(font)
  local enc, fam, series, shape, size = font:match("^\\([^/]+)/([^/]+)/([^/]+)/([^/]+)/([%d.]+)$")
  local style = {}
  if not shape then return style, nil end
  if shape:match("it") or shape:match("sl") then style.i = true end
  if shape:match("sc") then style.sc = true end
  if series:match("^b") then style.b = true end
  if fam:match("tt$") then style.tt = true end
  return style, tonumber(size)
end

local TAGS = { "b", "i", "sc", "sup", "tt" }

local function style_key(style)
  local k = {}
  for _, t in ipairs(TAGS) do if style[t] then k[#k + 1] = t end end
  return table.concat(k, "+")
end

-- Transforme les lignes d'une boîte en une chaîne lisible
local function render_box(lines)
  local tokens = {}   -- {kind="text", style=, text=} ou {kind="space", nobreak=, width=, size=}
  local boxes = {}    -- pile des \hbox ouvertes : {depth=, sup=}
  local nobreak = false
  local size = 10
  local skip_depth = nil  -- contenu d'un \insert, \mark, \vadjust ou \leaders

  local function in_sup()
    for _, b in ipairs(boxes) do if b.sup then return true end end
    return false
  end

  -- Un \kern n'est jamais un point de coupure : insécable par nature. Un
  -- ressort (\glue) l'est, sauf s'il suit \penalty10000. Des espaces
  -- consécutives forment un seul jeton, qui garde leur largeur cumulée et
  -- n'est insécable que si toutes le sont.
  local function add_space(width, is_kern)
    if width <= 0.01 then return end
    nobreak = nobreak or is_kern
    local last = tokens[#tokens]
    if last and last.kind == "space" then
      last.nobreak = last.nobreak and nobreak
      last.width = last.width + width
    else
      tokens[#tokens + 1] = { kind = "space", nobreak = nobreak, width = width, size = size }
    end
    nobreak = false
  end

  for _, line in ipairs(lines) do
    local dots, content = line:match("^(%.*)(.*)$")
    local depth = #dots
    if skip_depth and depth > skip_depth then
      goto continue
    end
    skip_depth = nil
    while #boxes > 0 and depth <= boxes[#boxes].depth do
      table.remove(boxes)
    end
    if matches(content, SKIP_CHILDREN) then
      skip_depth = depth
    elseif content:match("^\\[cx]?leaders") then
      -- points de conduite, filet répété : visibles
      tokens[#tokens + 1] = { kind = "text", style = {}, text = "<points>" }
      skip_depth = depth
    elseif content:match("^\\rule%(") then
      -- filet visible s'il a une largeur et une hauteur (pas un étai)
      local h, d, w = content:match("^\\rule%(([%d.*-]+)%+([%d.*-]+)%)x([%d.*-]+)")
      local function num(x) return tonumber(x) or 1 end  -- « * » : dimension courante
      if w and num(w) > 0 and num(h) + num(d) > 0 then
        tokens[#tokens + 1] = { kind = "text", style = {}, text = "<filet>" }
      end
    elseif content:match("^|") then
      -- texte de remplacement d'une \discretionary : ignoré
    elseif content:match("^\\hbox%(") then
      local shift = tonumber(content:match(", shifted (%-?[%d.]+)") or "0")
      boxes[#boxes + 1] = { depth = depth, sup = shift < 0 }
    elseif content:match("^\\penalty") then
      if tonumber(content:match("^\\penalty (%-?%d+)")) >= 10000 then
        nobreak = true
      end
    elseif content:match("^\\glue") then
      local w = content:match("^\\glue%(?[^%d%-]*%)? ?(%-?[%d.]+)")
      add_space(tonumber(w) or 0)
    elseif content:match("^\\kern ") then
      -- crénage explicite (\kern, \,) : espace s'il atteint 0,12 em ; en
      -- deçà, c'est une correction d'italique (\/ de \emph). Les crénages de
      -- police (« \kern-0.2 », sans espace) sont ignorés.
      local w = tonumber(content:match("^\\kern ?(%-?[%d.]+)")) or 0
      if w >= 0.12 * size then add_space(w, true) end
    elseif content:match("^\\kern") then
      -- crénage de police
    elseif ignored(content) then
      -- nœud sans texte
    else
      local font, text = content:match("^(\\%S+) (.*)$")
      if not font then
        -- nœud inconnu : montré tel quel, pour que le test échoue plutôt que
        -- d'omettre un contenu peut-être visible
        tokens[#tokens + 1] = { kind = "text", style = {}, text = "<?" .. content .. ">" }
      else
        local style, sz = font_style(font)
        -- corps de référence des espaces : celui du texte, pas de l'exposant
        if in_sup() then style.sup = true elseif sz then size = sz end
        text = text:gsub(ZWSP, "")
        if text ~= "" then
          tokens[#tokens + 1] = { kind = "text", style = style, text = text }
          nobreak = false
        end
      end
    end
    ::continue::
  end

  -- Une espace prend le style de ses voisins s'ils l'ont tous deux
  local segs = {}
  for i, tok in ipairs(tokens) do
    if tok.kind == "text" then
      segs[#segs + 1] = { key = style_key(tok.style), text = tok.text }
    else
      local prev, nxt = tokens[i - 1], tokens[i + 1]
      local s
      if tok.width < 0.2 * tok.size then
        s = tok.nobreak and "\\," or "\\:"
      else
        s = tok.nobreak and "~" or " "
        if tok.width > 0.55 * tok.size then s = s .. s end  -- espace doublée
      end
      local key = ""
      if prev and nxt and prev.kind == "text" and nxt.kind == "text"
        and style_key(prev.style) == style_key(nxt.style) then
        key = style_key(prev.style)
      end
      -- espace en tête ou en fin de capture : rendue visible (« ␣ » pour
      -- une espace sécable, invisible sinon dans le .tlg)
      if not (prev and nxt) then s = s:gsub(" ", "␣") end
      segs[#segs + 1] = { key = key, text = s }
    end
  end

  local out, cur = {}, nil
  for _, seg in ipairs(segs) do
    if cur and cur.key == seg.key then
      cur.text = cur.text .. seg.text
    else
      cur = { key = seg.key, text = seg.text }
      out[#out + 1] = cur
    end
  end
  local res = {}
  for _, seg in ipairs(out) do
    local open, close = "", ""
    if seg.key ~= "" then
      for t in seg.key:gmatch("[^+]+") do
        open = open .. "<" .. t .. ">"
        close = "</" .. t .. ">" .. close
      end
    end
    res[#res + 1] = open .. seg.text .. close
  end
  return table.concat(res)
end

------------------------------------------------------------------------------
-- Réduction du .log
------------------------------------------------------------------------------

local function read_lines(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local s = f:read("a"):gsub("\r\n", "\n")
  f:close()
  local t = {}
  for l in (s .. "\n"):gmatch("(.-)\n") do t[#t + 1] = l end
  return t
end

function harnais.reduce(lines)
  local out = {}
  local i = 1
  while i <= #lines do
    local l = lines[i]
    local id, desc = l:match("^SCPO%-CAS (%S+) | (.*)$")
    if id then
      out[#out + 1] = "== " .. id .. " | " .. desc
    elseif l:match("^SCPO%-ECART ") then
      out[#out + 1] = "@ecart " .. l:match("^SCPO%-ECART (.*)$")
    elseif l:match("^SCPO%-ADECIDER ") then
      out[#out + 1] = "@adecider " .. l:match("^SCPO%-ADECIDER (.*)$")
    elseif l:match("^SCPO%-HORS ") then
      out[#out + 1] = "@hors " .. l:match("^SCPO%-HORS (.*)$")
    elseif l:match("^SCPO%-DEBUT ") then
      local label = l:match("^SCPO%-DEBUT (.*)$")
      local box = {}
      i = i + 1
      while i <= #lines and not lines[i]:match("^SCPO%-FIN") do
        local b = lines[i]
        if b:match("^%.") then box[#box + 1] = b end
        i = i + 1
      end
      out[#out + 1] = label .. ": " .. render_box(box)
    elseif l:match("^! ") and not l:match("^! OK%.") then
      out[#out + 1] = "erreur: " .. l:sub(3)
    elseif l:match("Warning: Citation .+ undefined")
      or l:match("^Package biblatex Error") then
      -- « Citation `X' » ou « Citation 'X' » : la clé peut contenir une
      -- apostrophe (O'Neil), d'où un motif sur la phrase entière
      out[#out + 1] = "erreur: " .. l
    end
    i = i + 1
  end
  return table.concat(out, "\n") .. "\n"
end

function harnais.rewrite(source, result, engine, errlevels)
  local lines = assert(read_lines(source), "log introuvable : " .. source)
  local f = assert(io.open(result, "w"))
  f:write(harnais.reduce(lines))
  f:close()
end

------------------------------------------------------------------------------
-- Comparaison cas par cas
------------------------------------------------------------------------------

-- Découpe en cas ; lignes avant le premier cas : cas « (préambule) »
-- Un identifiant en double est noté dans `dups` (et fera échouer le test).
local function parse_cases(lines)
  local cases, order, dups = {}, {}, {}
  local cur = { id = "(préambule)", lines = {}, errors = {}, actuel = {} }
  cases[cur.id] = cur
  order[1] = cur.id
  for _, l in ipairs(lines) do
    local id = l:match("^== (%S+)")
    if id then
      if cases[id] then dups[#dups + 1] = id end
      cur = { id = id, lines = {}, errors = {}, actuel = {}, header = l }
      if not cases[id] then order[#order + 1] = id end
      cases[id] = cur
    elseif l:match("^actuel: ") then
      -- .tlg : rendu fautif enregistré d'un écart connu
      cur.actuel[#cur.actuel + 1] = l:sub(#"actuel: " + 1)
    elseif l:match("^erreur: ") then
      cur.errors[#cur.errors + 1] = l
    elseif l:match("^@ecart%f[%s%z]") then
      cur.ecart = l:match("^@ecart%s*(.-)%s*$")
    elseif l:match("^@adecider%f[%s%z]") then
      cur.adecider = l:match("^@adecider%s*(.-)%s*$")  -- "" est vrai en Lua
    elseif l:match("^@hors%f[%s%z]") then
      cur.hors = l:match("^@hors%s*(.-)%s*$")
    elseif l:match("^%%") or l:match("^%s*$") then
      -- commentaire ou ligne vide du .tlg
    else
      cur.lines[#cur.lines + 1] = l
    end
  end
  return cases, order, dups
end

-- Points de dev/decisions.md : première colonne des tableaux (« | P-35, P-19 | »).
-- Lu depuis le dossier principal (l3build y exécute compare).
local function decision_points()
  local f = io.open("dev/decisions.md", "r")
  if not f then return nil end
  local points = {}
  for line in f:lines() do
    local first = line:match("^|%s*([^|]-)%s*|")
    if first then
      for p in first:gmatch("[PT]%-%d+") do points[p] = true end
    end
  end
  f:close()
  return points
end

-- Points d'une marque \ECART (« P-03, P-35 ») qui n'existent pas dans
-- decisions.md, ou liste mal formée
local function unknown_points(ecart, points)
  local bad = {}
  for item in (ecart .. ","):gmatch("%s*([^,]*),") do
    if not item:match("^[PT]%-%d+$") or not points[item] then
      bad[#bad + 1] = item == "" and "(vide)" or item
    end
  end
  return bad
end

local function same(a, b)
  if #a ~= #b then return false end
  for i = 1, #a do if a[i] ~= b[i] then return false end end
  return true
end

local function block(title, lines)
  local t = { "  " .. title }
  if #lines == 0 then t[#t + 1] = "    (rien)" end
  for _, l in ipairs(lines) do t[#t + 1] = "    " .. l end
  return table.concat(t, "\n")
end

function harnais.compare(difffile, tlgfile, logfile, cleanup, name, engine)
  local tolerer = os.getenv("SCPO_ECARTS") == "tolerer"
  local got_cases, got_order, got_dups = parse_cases(assert(read_lines(logfile)))
  local exp_cases, exp_order, exp_dups = parse_cases(assert(read_lines(tlgfile)))
  local report, failures, gaps = {}, {}, {}
  local counts = { ok = 0, xfail = 0, adecider = 0, hors = 0, fail = 0 }
  local points = decision_points()

  local function fail(id, why, exp, got, actuel)
    counts.fail = counts.fail + 1
    failures[#failures + 1] = "ÉCHEC " .. id .. " : " .. why .. "\n"
      .. block("attendu (.tlg) :", exp or {}) .. "\n"
      .. (actuel and (block("rendu fautif enregistré (actuel:) :", actuel) .. "\n") or "")
      .. block("obtenu :", got or {})
  end

  for _, id in ipairs(got_dups) do
    fail(id, "identifiant de cas en double dans le .lvt", {}, {})
  end
  for _, id in ipairs(exp_dups) do
    fail(id, "identifiant de cas en double dans le .tlg", {}, {})
  end

  for _, id in ipairs(got_order) do
    local got, exp = got_cases[id], exp_cases[id]
    if #got.errors > 0 then
      -- une erreur fait échouer le cas, quel que soit son statut
      local all = {}
      for _, l in ipairs(got.errors) do all[#all + 1] = l end
      for _, l in ipairs(got.lines) do all[#all + 1] = l end
      fail(id, "erreur pendant la compilation", exp and exp.lines or {}, all)
    elseif got.ecart and not points then
      fail(id, "dev/decisions.md introuvable : points de \\ECART{" .. got.ecart
        .. "} non vérifiables", exp and exp.lines or {}, got.lines)
    elseif got.ecart and #unknown_points(got.ecart, points) > 0 then
      fail(id, "\\ECART{" .. got.ecart .. "} : point(s) absent(s) de dev/decisions.md : "
        .. table.concat(unknown_points(got.ecart, points), ", "),
        exp and exp.lines or {}, got.lines)
    elseif got.adecider and got.ecart then
      -- un cas à décider n'est pas comparé : il ne peut pas être un écart
      fail(id, "marqué à la fois \\ADECIDER et \\ECART", exp and exp.lines or {}, got.lines)
    elseif got.hors and (got.ecart or got.adecider) then
      -- un cas hors périmètre n'est pas comparé : ni écart ni à décider
      fail(id, "\\HORSPERIMETRE avec \\ECART ou \\ADECIDER", exp and exp.lines or {}, got.lines)
    elseif got.hors and not points then
      fail(id, "dev/decisions.md introuvable : point de \\HORSPERIMETRE{" .. got.hors
        .. "} non vérifiable", exp and exp.lines or {}, got.lines)
    elseif got.hors and #unknown_points(got.hors, points) > 0 then
      fail(id, "\\HORSPERIMETRE{" .. got.hors .. "} : point absent de dev/decisions.md",
        exp and exp.lines or {}, got.lines)
    elseif id ~= "(préambule)" and #got.lines == 0 then
      -- un cas qui ne capture rien ne vérifie rien, quel que soit son statut
      fail(id, "aucune note ni aucun texte vérifié (\\VERIFIER manquant ?)",
        exp and exp.lines or {}, {})
    elseif id ~= "(préambule)" and not exp then
      fail(id, "aucun bloc « == " .. id .. " » dans le .tlg"
        .. (got.adecider and " (même à décider : `== id` puis `@adecider`)" or ""),
        {}, got.lines)
    elseif got.adecider and not exp.adecider then
      fail(id, "marqué \\ADECIDER dans le .lvt mais pas dans le .tlg", exp.lines, got.lines)
    elseif exp.adecider and not got.adecider then
      fail(id, "marqué @adecider dans le .tlg mais pas dans le .lvt", exp.lines, got.lines)
    elseif (got.hors or false) ~= (exp.hors or false) then
      fail(id, "\\HORSPERIMETRE et @hors : présents d'un seul côté, ou points différents",
        exp.lines, got.lines)
    elseif got.hors and (#exp.lines > 0 or #exp.actuel > 0) then
      fail(id, "cas hors périmètre avec un rendu attendu dans le .tlg (il n'est pas comparé)",
        exp.lines, got.lines)
    elseif got.hors then
      counts.hors = counts.hors + 1
      report[#report + 1] = "  HORS PÉRIMÈTRE " .. id .. " (" .. got.hors .. ")\n"
        .. block("rendu actuel (non garanti) :", got.lines)
    elseif id ~= "(préambule)" and not got.adecider and #exp.lines == 0 then
      fail(id, "bloc du .tlg sans rendu attendu", {}, got.lines)
    elseif got.ecart and #exp.actuel == 0 then
      fail(id, "écart connu sans rendu fautif enregistré (lignes « actuel: » du .tlg)",
        exp.lines, got.lines)
    elseif not got.ecart and #exp.actuel > 0 then
      fail(id, "lignes « actuel: » dans le .tlg pour un cas sans \\ECART", exp.lines, got.lines)
    elseif got.adecider then
      counts.adecider = counts.adecider + 1
      report[#report + 1] = "  À DÉCIDER " .. id .. " (" .. got.adecider .. ")\n"
        .. block("rendu actuel :", got.lines)
    elseif id == "(préambule)" then
      if #got.lines > 0 then fail(id, "sortie avant le premier cas", {}, got.lines) end
    elseif same(exp.lines, got.lines) then
      if got.ecart then
        fail(id, "XPASS : l'écart " .. got.ecart
          .. " est corrigé ; le testeur doit retirer \\ECART{" .. got.ecart
          .. "} et les lignes « actuel: »",
          exp.lines, got.lines)
      else
        counts.ok = counts.ok + 1
      end
    elseif got.ecart and not same(exp.actuel, got.lines) then
      -- ni l'attendu ni le défaut connu : régression ou correction partielle,
      -- toujours un échec (le testeur met à jour « actuel: » après examen)
      fail(id, "écart modifié (" .. got.ecart .. ") : le rendu n'est ni l'attendu"
        .. " ni le rendu fautif enregistré",
        exp.lines, got.lines, exp.actuel)
    elseif got.ecart then
      counts.xfail = counts.xfail + 1
      gaps[#gaps + 1] = "ÉCART CONNU " .. id .. " (" .. got.ecart .. ")\n"
        .. block("attendu (.tlg) :", exp.lines) .. "\n" .. block("obtenu :", got.lines)
    else
      fail(id, "rendu différent de l'attendu", exp.lines, got.lines)
    end
  end
  for _, id in ipairs(exp_order) do
    if id ~= "(préambule)" and not got_cases[id] then
      fail(id, "cas du .tlg absent du test", exp_cases[id].lines, {})
    end
  end

  if not cleanup then
    print(string.format("  %s : %d conformes, %d écarts connus%s, %d à décider, %d hors périmètre, %d régressions ou erreurs",
      name, counts.ok, counts.xfail, tolerer and " (tolérés)" or "",
      counts.adecider, counts.hors, counts.fail))
    if os.getenv("SCPO_VERBOSE") then
      for _, g in ipairs(gaps) do print("  " .. g) end
      for _, r in ipairs(report) do print(r) end
    end
  end

  -- <test>.<moteur>.rapport, toujours écrit : écarts connus et cas à décider
  local rapport = difffile:gsub("%.diff$", "") .. ".rapport"
  local r = assert(io.open(rapport, "w"))
  local all = {}
  for _, g in ipairs(gaps) do all[#all + 1] = "  " .. g end
  for _, x in ipairs(report) do all[#all + 1] = x end
  r:write(table.concat(all, "\n\n"), "\n")
  r:close()

  -- <test>.<moteur>.diff : régressions et erreurs, puis écarts connus s'ils
  -- font échouer la suite
  local echecs = {}
  for _, x in ipairs(failures) do echecs[#echecs + 1] = x end
  if not tolerer then
    for _, g in ipairs(gaps) do echecs[#echecs + 1] = g end
  end
  if #echecs == 0 then
    os.remove(difffile)
    return 0
  end
  local f = assert(io.open(difffile, "w"))
  f:write(table.concat(echecs, "\n\n"), "\n")
  f:close()
  return 1
end

return harnais
