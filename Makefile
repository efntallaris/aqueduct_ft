PDF=paper.pdf
TEX=paper.tex

.PHONY: all clean $(PDF)

all: $(PDF)

$(PDF):
	latexmk -pdf -silent $(TEX)

clean:
	latexmk -C
