-- Configuration l3build du paquet biblatex-sciencespo.
-- À lancer uniquement dans l'image TeX Live : `make ctan`, ou
-- `docker compose run --rm latex l3build <cible>`.

module = "biblatex-sciencespo"

-- Répertoire de travail d'l3build, séparé des sorties de latexmk (build/)
-- pour que `l3build clean` n'efface pas les caches de build/.cache.
builddir = "./build/l3build"

-- Le style : fichiers livrés tels quels (pas de .dtx ni de .ins)
sourcefiledir = "tex"
sourcefiles   = {"*.bbx", "*.cbx", "*.dbx", "*.def"}
installfiles  = sourcefiles
unpackfiles   = { }

-- Documentation : le PDF versionné est fourni tel quel (produit par `make demo`),
-- avec sa source et les .bib d'exemple ; l3build ne le recompile pas.
docfiledir    = "doc"
docfiles      = {"biblatex-sciencespo.tex", "biblatex-sciencespo.pdf", "*.bib"}
typesetfiles  = { }

textfiles     = {"README.md", "LICENSE"}
ctanreadme    = "README.md"

-- Ne jamais effacer de PDF ou de journal hors de builddir
cleanfiles    = {"*.zip"}

typesetexe    = "xelatex"

------------------------------------------------------------------------------
-- Tests de non-régression (testfiles/, voir testfiles/README.md)
-- `make check`, ou `make check T=loc-ibid` pour un seul test.
------------------------------------------------------------------------------

-- XeLaTeX, comme le manuel
stdengine     = "xetex"
checkengines  = {"xetex"}

-- testfiles/*.lvt ; testfiles/support/ (préambule, fixtures.bib) est copié
-- dans le dossier de test par l3build (valeur par défaut, rendue explicite)
testfiledir   = "./testfiles"
testsuppdir   = testfiledir .. "/support"

-- Passe 1 : LaTeX écrit le .bcf ; Biber ; passes 2 et 3 : rendu.
-- Toujours trois passes : sans bibliographie (passe 1), un test qui ne
-- contient que des écarts connus serait jugé « stable » trop tôt.
checkruns      = 3
forcecheckruns = true
function runtest_tasks(name, run)
  if run == 1 then
    return 'biber --quiet "' .. name .. '"'  -- nom contrôlé par checkinit_hook
  end
  return ""
end

-- Avant de compiler, la vérification échoue si l'inventaire des tests est
-- suspect : aucun test (suite supprimée), un .tlg sans .lvt (test supprimé
-- ou renommé), ou un nom de test hors [A-Za-z0-9._-] (passé à un shell).
function checkinit_hook()
  local lvt = filelist(testfiledir, "*.lvt")
  if #lvt == 0 then
    print("\n  Aucun test (.lvt) dans " .. testfiledir .. "\n")
    return 1
  end
  for _, f in ipairs(lvt) do
    if not f:match("^[%w._-]+$") then
      print("\n  Nom de test refusé (caractères hors [A-Za-z0-9._-]) : " .. f .. "\n")
      return 1
    end
  end
  local orphelins = {}
  for _, tlg in ipairs(filelist(testfiledir, "*.tlg")) do
    local nom = tlg:gsub("%.tlg$", "")
    if not fileexists(testfiledir .. "/" .. nom .. ".lvt") then
      orphelins[#orphelins + 1] = tlg
    end
  end
  if #orphelins > 0 then
    print("\n  Référence sans test (.lvt manquant) : " .. table.concat(orphelins, ", ") .. "\n")
    return 1
  end
  return 0
end

-- Lignes du .log non coupées (URL, titres longs)
maxprintline  = 9999

-- Le .log est réduit aux notes vérifiées, rendues en une ligne lisible, puis
-- comparé au .tlg cas par cas (écarts connus, cas à décider)
-- (build.lua est lu avant les valeurs par défaut d'l3build : le type « log »
-- est donc déclaré en entier)
local harnais = dofile(testfiledir .. "/harnais.lua")
test_types = {
  log = {
    test        = ".lvt",
    generated   = ".log",
    reference   = ".tlg",
    expectation = ".lve",
    rewrite     = harnais.rewrite,
    compare     = harnais.compare,
  },
}
test_order = {"log"}
