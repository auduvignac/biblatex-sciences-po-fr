# Configuration de latexmk : XeLaTeX + Biber, sorties dans build/
# À lancer depuis la racine du dépôt (make pdf, make demo...).

use Cwd;
my $root = getcwd();

# 5 = PDF produit par XeLaTeX
$pdf_mode = 5;

# S'arrêter à la première erreur, avec un message « fichier:ligne: erreur ».
# %P (et non %S) transmet le code de l'option -pretex, utilisée par `make demo`.
$xelatex = 'xelatex -interaction=nonstopmode -halt-on-error -file-line-error -synctex=1 %O %P';

# Compiler dans le dossier du document (comme -cd) : les .bib qui l'accompagnent
# sont alors trouvés directement. Sinon Biber les cherche avec kpsewhich, une fois
# par fichier et par refsection, ce qui multiplie par cinq la durée du manuel.
$do_cd = 1;

# Chemins absolus, puisque la compilation se fait dans le dossier du document
$out_dir = "$root/build";
$aux_dir = "$root/build";

# Rendre visible le style Sciences Po (bbx, cbx, dbx, def)
ensure_path('TEXINPUTS', "$root/tex//");
