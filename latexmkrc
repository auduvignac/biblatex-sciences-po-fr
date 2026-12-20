# Configuration de latexmk : XeLaTeX + Biber, sorties dans build/

# 5 = PDF produit par XeLaTeX
$pdf_mode = 5;

# S'arrêter à la première erreur, avec un message « fichier:ligne: erreur ».
# %P (et non %S) transmet le code de l'option -pretex, utilisée par `make demo`.
$xelatex = 'xelatex -interaction=nonstopmode -halt-on-error -file-line-error -synctex=1 %O %P';

$out_dir = 'build';
$aux_dir = 'build';

# Rendre visible le style Sciences Po (bbx, cbx, def, cfg)
ensure_path('TEXINPUTS', './style//');
