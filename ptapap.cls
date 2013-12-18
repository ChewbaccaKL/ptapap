%% Class to render PTA paper
%% Please see the informations, terms and conditions at the end
%% of this file

\NeedsTeXFormat{LaTeX2e}

\ProvidesClass{ptapap}[2013/12/13 v0.1 Polish
  AstronomicalSociety]

\RequirePackage{xparse}
\RequirePackage{trimspaces}
\RequirePackage{xstring}
\RequirePackage[T1]{fontenc}
\RequirePackage[utf8]{inputenc}
\RequirePackage{fancyhdr}
\RequirePackage{graphicx}

% private keywords are prefixed with \pta@

\def \pta@csdef {\expandafter \def \csname}
\def \pta@csedef{\expandafter \edef \csname}


%    ****************************************
%    *               OPTIONS                *
%    ****************************************

% Option values are now declared first thing.  Defaults are set to
% 10 point, onesided, draft (ie not draft) mode (BBF 10/31/94)
\DeclareOption{draft}{\renewcommand\@draftmark{1}}
\DeclareOption{final}{\renewcommand\@draftmark{0}}
\ProcessOptions*
\LoadClass[10pt]{article}
\RequirePackage{geometry}
% \geometry{b5paper,margin=2cm,includehead,includefoot}
\geometry{papersize={170mm,250mm},
  left=2cm, right=2cm, top=2cm, bottom=2cm}



% Auxiliary macros

\expandafter \def
\expandafter \pta@GobbleMeaningPrefix 
             \meaning \empty
             {}

\def \ptaTraceAll{\tracingall\tracingcommands=3\tracinglostchars=2\relax}

\def \pta@ProcessKeywords
    #1% #1 is the macro, it must a single token, not {tokens}
    % followed a sequence of characters ended by \relax\relax
    {\begingroup
      % #1 is applied to every keyword, i.e. anything separated by
      % a space or comma.
      \@tempcnta 0% outside {}
      \def \a{\futurelet \c \b}%
      \def \b{%
        \ifcase
           0%
           \if \c\space 1\fi
           \if ,\c      1\fi
           \if \c\relax 
               \ifnum\@tempcnta=1 1\else 2\fi\fi
           \relax
           \ifnum \@tempcnta=0%
               \aftergroup #1%
               \aftergroup {%
               \@tempcnta=1\fi
           \expandafter \A
        \or
           \ifnum \@tempcnta=1%
               \aftergroup }%
               \@tempcnta=0%
           \fi
           \expandafter \Z
        \or
           \expandafter \endgroup
        \fi
      }%
      \def \A##1{\aftergroup##1\a}%
      \def \Z{\afterassignment\a \let\c= }%
      \a
    }

% Parsing \author:
% The following forms are valid:

% \author{First Last}
% \author*{First Last}
% \author{First Last}[email@domain, http://url, AFFILKEYWORD AFFILKEYWORD2]
% \author[KEYWORDS]{First Last} is also ok
%
% the starred version of author indicates the corresponding
% author.
%
% If there is no corresponding author, the first author with an
% email is selected as corresponding. If there is no such one,
% the very first is selected as corresponding author

\newcount \NoOfAuthors
\NoOfAuthors=0
\newcount \NoOfAffiliations
\NoOfAffiliations=0
\def \CorrespondingAuthorNo{-100000}

\DeclareDocumentCommand \author {s o m o}{
  \advance \NoOfAuthors 1
  \IfBooleanTF{#1}{%
    \ifnum \CorrespondingAuthorNo<0
      \edef \CorrespondingAuthorNo{\number \NoOfAuthors}
    \else
       \ClassError{ptapap}%
          {There must be only ONE corresponding author}%
          {Only one \string\author* is implemented}%
    \fi}{}%
  \pta@csedef Author::\number \NoOfAuthors\endcsname{#3}%
  %\expandafter \show \csname Author::\number \NoOfAuthors\endcsname
  \begingroup
     \let \NoValue=\empty
     \edef \a{\endgroup\def \noexpand \tmpKeywords{#2 #4}}\a
  \pta@csedef AuthAffil::\number \NoOfAuthors\endcsname{}
  {\aftergroup \pta@ProcessKeywords
   \aftergroup \pta@SingleKeyword
   \let~\expandafter
  ~~~}~\pta@GobbleMeaningPrefix\meaning \tmpKeywords
  \relax \relax \relax
}

\def \pta@EmailCS#1{%
  \ifnum #1=0
      \expandafter \pta@EmailCS \expandafter \NoOfAuthors
  \else
      Email::\number\numexpr #1\relax
  \fi}

\def \pta@undefAffil{\ClassError{ptapap}{Undefined affiliation}{}}

% Parse the keyword
% If it contains @, it's an email
% If it contains ://, it's an url
% Otherwise it's a keyword for affiliating institute.
\def \pta@SingleKeyword#1{%
  \IfSubStr{#1}{\string @}{%
    % This is an email, add it to list of emails
    \edef \next {\ifcsname \pta@EmailCS0\endcsname
      \csname \pta@EmailCS0\endcsname, \fi
      #1}
    \expandafter \let \csname \pta@EmailCS0\endcsname=\next
  }{%
    \IfSubStr{#1}{://}{%
      % This is an URL, set up a single url
      \ifcsname URL::\number \NoOfAuthors\endcsname
         \ClassError{ptapap}{Author's URL defined twice!}{}
      \else
         \pta@csedef URL::\number\NoOfAuthors\endcsname{#1}
      \fi
    }{%
      % Add affiliations
      %
      \pta@csedef AuthAffil::\number \NoOfAuthors\endcsname{%
          \csname AuthAffil::\number \NoOfAuthors\endcsname
        \pta@procAffil{#1}%
      }%
      \ifcsname Affil::#1::No\endcsname
      \else
          \advance \NoOfAffiliations 1
          \pta@csedef Affil::#1::No\endcsname{\number\NoOfAffiliations}%
          \pta@csedef Affil::\number\NoOfAffiliations::Id\endcsname {#1}%
      \fi
    }}}

\let \pta@procAffil=\relax



% Process the affiliation
% \affil[KEYWORD]{Definition}

\DeclareDocumentCommand \affil {o m}{\let\\=\relax
  \pta@csedef Affil::#1::Text\endcsname{#2}}


\renewcommand \maketitle {\par
  \vbox {\let \\=\break
    \raggedright
    \noindent \LARGE\bf
    \@title
    \setbox0=\hbox{Yy()\{\}}%
    \baselineskip=1.2\dimexpr\ht0+\dp0\relax\par
  }
  \kern 2\baselineskip
  \setbox \headtitlebox=\hbox{%
    \ifcsname @headtitle\endcsname
    \@headtitle
    \else
    \@title
    \fi}%
  \ifdim \wd \headtitlebox>0.9\hsize
      \ClassError{ptapap}{
        \ifcsname @headtitle\endcsname
          The title you provided in^^J \string\headtitle{...}^^Jis
          still too long. It must be fit into a single line.^^JIt's
          ok to provide a title in the abbreviated form,^^Jlike
          \string \headtitle{Pulsation of $\delta$ Scuti\dots}.
        \else
          The title as specified by \string\title{...} is too
          long^^Jand cannot be fit in the running head.^^JPlease
          provide the shorter version using^^J^^J \space\space\space\string
          \headtitle{abbreviated title}^^J^^Jto use in the head of article.
        \fi}{}
  \fi
  %
  %
  % Enumerate authors
  %
  \vbox{\noindent\strut\raggedright
    \count0=0
    % \expandafter \show \csname Author::2\endcsname
    \global\setbox\headauthorsbox=\hbox{\csname Author::1\endcsname}
    \loop
        \advance \count0 1
        \count1=0
        \ifnum \count0>1
            \global\setbox \headauthorsbox=\hbox{%
              \unhbox \headauthorsbox
              , \csname Author::\number\count0\endcsname}%
        \fi
        \hbox{\csname Author::\number\count0\endcsname
          \def \pta@procAffil{\advance\count1 1\@gobble}%
          \csname AuthAffil::\number\count0\endcsname
          \count2=1
          \def \pta@procAffil####1{%
            \csname Affil::####1::No\endcsname
            \message{**>>1=\the\count1, 2=\the\count2 **}%
            \ifnum\count2=\count1\relax\else \cdot\fi
            \advance \count2 1
          }%
          $^{\csname AuthAffil::\number \count0\endcsname}$%
        }%
        \ifnum \count0<\NoOfAuthors
           \ifnum \count0<\numexpr \NoOfAuthors-1\relax
              ,
           \else
              , and~%
           \fi
        \fi
     \ifnum \count0<\NoOfAuthors\relax\repeat
     \ifdim \wd\headauthorsbox>0.9\hsize
       \global\setbox\headauthorsbox=\hbox{%
         \csname Author::1\endcsname, et al.}%
     \fi
  }

  {\setbox0=\vbox{
      \kern\baselineskip
      \count0=0
      \loop
        \advance \count0 1
        \raggedright
        \noindent \parshape 1 2em \dimexpr \hsize-2em\relax
        \llap{\number\count0: }%
        \let\\=\break
        \csname Affil::%
        \csname Affil::\number\count0::Id\endcsname
        ::Text\endcsname\par
      \ifnum\count0<\NoOfAffiliations \repeat}
    \unvbox0}
  \medskip
  \noindent Received: {\it filled by editor}\par
  \bigskip
  \bigskip
}

\newbox \headtitlebox
\newbox \headauthorsbox


\newcommand \headtitle[1]{\gdef \@headtitle{#1}}

% Abstract
\renewenvironment{abstract}%
{\par\begingroup
  \leftskip=2em
  \rightskip=\leftskip
  \small
  \@afterindentfalse
  \@afterheading
}
{\par\endgroup\bigskip}

\def \ArticleFirstPage{51}

\setcounter{page}{\ArticleFirstPage}

\def
\ptaFootFieldSeparator{\leavevmode\kern2pt\vrule\kern2pt\relax}

\def \ptaJournalDate{Nov 3, 2013}
\def \ptaJournalVolume{vol.~123}
\def \ptaArticleURL{pta.edu.pl/proc/2013nov3/123}
\def \ptaJournalName{PTA Proceedings}

\def \ptaFooter{%
  \ifodd \thepage
    \ptaArticleURL\hfill
    \ptaJournalName
    \ptaFootFieldSeparator
    \ptaJournalDate
    \ptaFootFieldSeparator
    \ptaJournalVolume
    \ptaFootFieldSeparator
    \thepage
  \else
    \thepage
    \ptaFootFieldSeparator
    \ptaJournalName
    \ptaFootFieldSeparator
    \ptaJournalDate
    \ptaFootFieldSeparator
    \ptaJournalVolume
    \hfill
    \ptaArticleURL
  \fi
}

\def \ptaHeader{%
  ~\copy\ifodd \thepage
      \headtitlebox
  \else
      \headauthorsbox
  \fi~}

\fancypagestyle{firstpage}{
\fancyhf{}
\fancyfoot[C]{\ptaFooter} 
\renewcommand{\footrulewidth}{0.1pt}
\renewcommand{\headrulewidth}{0pt}
}

\fancypagestyle{regularpage}{
\fancyhf{}
\fancyfoot[C]{\ptaFooter} 
\fancyhead[C]{\ptaHeader} 
\renewcommand{\footrulewidth}{0.1pt}
\renewcommand{\headrulewidth}{0.1pt}
}
\pagestyle{regularpage}
\thispagestyle{firstpage}



% Sections and subsections

\long \def \section
{\@startsection
  {section}%
  {1}%
  {\z@}%
  {-\baselineskip}
  {\baselineskip}
  {\ptaStyleSection}
}

\long \def \subsection
{\@startsection
  {subsection}%
  {2}%
  {\z@}%
  {-\baselineskip}
  {\baselineskip}
  {\ptaStyleSubSection}
}


\def \ptaStyleSection{\textbf}
\def \ptaStyleSubSection{\textsl}

\endinput


TERMS AND CONDITIONS:


Coding author: Krzysztof Leszczyński <chris@camk.edu.pl>

Copyright: Polish Astronomical Society – http://www.pta.edu.pl

BSD 3-clause license


Copyright (c) 2013, Polish Astronomical Society – http://www.pta.edu.pl
All rights reserved.

Redistribution and use in source and binary forms, with
or without modification, are permitted provided that the
following conditions are met:

1. Redistributions of source code must retain the above
   copyright notice, this list of conditions and the following
   disclaimer.

2. Redistributions in binary form must reproduce the above
   copyright notice, this list of conditions and the following
   disclaimer in the documentation and/or other materials
   provided with the distribution.

3. Neither the name of the Polish Astronomical Society nor the
   names of its contributors may be used to endorse or promote
   products derived from this software without specific prior
   written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND
CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES,
INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR
CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR
OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE,
EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

END OF TERMS AND CONDITIONS


Local Variables:
mode: latex
coding: utf-8
End:
