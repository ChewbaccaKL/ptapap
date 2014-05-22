# LaTeXMake
# It tries to latex & bibtex the file as should make do.
#
# Licence: GPL version 2.
# Author: Krzysztof Leszczynski <chris@camk.edu.pl>
# Please refer to: http://users.camk.edu.pl/chris/projects/latexmake
#
#
# Quick help:
#
# This makefile tries to find out the job name of LaTeX file and run 
# as may latex and bibtexs as needed but no more.
#
# The parameters are kept in Makefile.job, the file is created
# automagically and can be removed using: make distclean or make cleandeps
#
# This Makefile keeps its eye on .eps and other files. They
# contribute to .dvi or .pdf dependencies.
#
# Synopsis:
#   make
#   make all
#     -- Make a pdf file directly or using dvi
#
#   make clean
#     -- delete files except .tex and .bib
#		
#   make bibtex
#     -- Run BiBTeX, you should NOT run this make, it's not needed.
#

include Makefile.job

ifdef JOB

# Put  local rules and assignments into $(JOB).make file
-include $(JOB).make


-include $(JOB).deps

all: $(JOB).pdf

DVIPDFDEPS = $(JOB).tex $(JOB).aux.stamp $(DEPENDENCIES) Makefile

$(JOB).dvi: $(DVIPDFDEPS)
	grep -q ^.bibdata $(JOB).aux && $(MAKE) .bibtex || true
	$(LATEXPROG) $(LATEXFLAGS) $(JOB) < /dev/null
	cmp $(JOB).aux $(JOB).aux.stamp || make .forcedvi
	grep 'LaTeX.*Label.*Rerun' $(JOB).log && make .forcedvi || true

$(JOB).pdf: $(DVIPDFDEPS)
	if [ -r $(JOB).dvi ]; then rm $(JOB).dvi; fi
	$(MAKE) $(JOB).dvi
	if [ -r $(JOB).dvi ]; then $(MAKE) .dvitopdf; fi

.dvitopdf:
	dvips $(JOB).dvi
	ps2pdf $(JOB).ps tmp.pdf && mv tmp.pdf $(JOB).pdf && unlink $(JOB).ps

.bibtex:
	bibtex $(JOB).aux

.forcedvi:
	echo MAKELEVEL=$(MAKELEVEL)
	- cp $(JOB).aux $(JOB).aux.stamp
	sleep 1
	touch $(JOB).aux.stamp
	make $(JOB).dvi

$(JOB).aux.stamp:
	$(MAKE) .forcedvi

.PHONY: clean distclean .dvitopdf .forcedvi all

clean:
	for a in deps fls aux aux.stamp bbl blg dvi log pdf; do rm $(JOB).$$a & true; done

distclean: clean cleandeps

cleandeps:
	-rm Makefile.job $(JOB).deps

endif

#
# The end of usable make
# The rest is an initialization
#


Makefile.job: 
	rm -f $@.tmp
	echo "# Please edit and save this file before going on with text processing." >> $@.tmp
	echo "# JOB name is the name of make TeX file without .tex or .aux extension" >> $@.tmp
	for a in $(TMPJOB); do b=`basename "$$a" .aux`; c=`basename "$$b" .tex`; echo "JOB = $$c"; done|sort|uniq >> $@.tmp
	echo "" >> $@.tmp
	echo "# You can run either latex, pdflatex or other program that produces pdf or dvi" >> $@.tmp
	echo "# from a .tex file" >> $@.tmp
	echo "LATEXPROG=$(LATEXPROG)" >> $@.tmp
	tty && ("$${EDITOR}" $@.tmp || editor $@.tmp || vi $@.tmp || rm $@.tmp) || true
	mv $@.tmp $@
	echo "===$(strip $(TMPJOBt))==="


ifndef JOB
TMPJOBt = $(wildcard *.aux) $(shell grep -l documentclass *.tex)
ifeq ($(strip $(TMPJOBt)),)
TMPJOB = the-name-of-latex-job.tex
else
TMPJOB = $(TMPJOBt)
endif
else

$(JOB).deps: $(JOB).fls
	rm $@ || true
	[ -s $^ ] && echo LATEXFLAGS += -recorder >> $@
	( grep  '^[IO][NU]T\?PUT [^/]' $(JOB).fls|sed -e 's/^/J_/;s/PUT / += /'; \
	  for a in tex aux dvi pdf; do echo J_OUT += $(JOB).$$a; done) |sort|uniq >> $@
	echo 'DEPENDENCIES = $$(filter-out $$(J_OUT),$$(J_IN))' >> $@

$(JOB).fls:
	echo "\\csname @@end\\endcsname\\relax"
	echo '\\documentclass{minimal}\\begin{document}xx\\end{document}' > temporary-make.tex
	$(LATEXPROG) -recorder temporary-make < /dev/null
	[ -r temporary-make.fls ] && echo > $@ || true
	- rm -f temporary-make*
	touch $@

endif

ifndef LATEXPROG
ifeq ($(strip $(wildcard *.eps)),)
LATEXPROG = pdflatex
else
LATEXPROG = latex
endif
endif

