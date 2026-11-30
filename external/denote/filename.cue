package denote

// Denote file-naming scheme (default component order).
// https://protesilaos.com/emacs/denote
//
// This is an encoding of stock Denote, not a fork.
// Customize faces (slug functions, encryption extensions, component
// reorder) are out of scope.
//
// Assembled name (default order):
//
//	[@@]IDENTIFIER[==SIGNATURE][--TITLE][__KEYWORDS].EXT
//
// IDENTIFIER and EXT are required.
// TITLE is required in this encoding (empty-title notes are omitted).
// SIGNATURE and KEYWORDS are optional.
// KEYWORDS is one or more sluggified tokens joined by `_`.
// The `__` separator is present only when keywords is non-empty.
//
// The identifier is any unique string. It does not need to be a date.
// The default generator is compact local date-time `YYYYMMDDTHHMMSS`
// (`denote-date-identifier-format`). When the identifier matches that
// form and is the first component, the `@@` delimiter is optional.
// Otherwise the identifier is written as `@@IDENTIFIER`.
//
// This encoding forbids `.` and `/` in an identifier, and forbids the
// component tokens `==`, `--`, `__`, and `@@` as substrings, so a name
// can be parsed. Stock Denote’s “any string” is wider.

_idPattern: "[A-Za-z0-9+]+(?:[-_][A-Za-z0-9+]+)*"
_dtPattern: "[0-9]{8}T[0-9]{6}"

#Identifier: string & =~"^(\(_idPattern))$"

#DateTimeIdentifier: #Identifier & =~"^(\(_dtPattern))$"

// Default identifier: local date-time `YYYYMMDDTHHMMSS`.
#DateTimeIdentifierStruct: {
	year:   int & >=1000 & <=9999
	month:  int & >=1 & <=12
	day:    int & >=1 & <=31
	hour:   int & >=0 & <=23
	minute: int & >=0 & <=59
	second: int & >=0 & <=59
}

#Slug: string & =~"^[a-z0-9]+(-[a-z0-9]+)*$"

#Signature: #Slug
#TitleSlug: #Slug
#Keyword:   #Slug

// Extension without the leading dot (`org`, `md`, `txt`).
#Extension: string & =~"^[a-z0-9]+$"

#KeywordsString: string & =~"^[a-z0-9]+(-[a-z0-9]+)*(?:_[a-z0-9]+(-[a-z0-9]+)*)*$"

#FileNameStruct: {
	identifier: #Identifier
	signature?: #Signature
	title:      #TitleSlug
	keywords: [...#Keyword]
	extension: #Extension
}

// Practical whole-name check (default component order).
// Datetime identifiers may omit `@@`. Other identifiers use `@@`.
// Prefer #FileNameStruct when fields are known.
#FileName: string & =~"^((@@(\(_idPattern)))|(\(_dtPattern)))(==[a-z0-9]+(-[a-z0-9]+)*)?(--[a-z0-9]+(-[a-z0-9]+)*)?(__[a-z0-9]+(-[a-z0-9]+)*(?:_[a-z0-9]+(-[a-z0-9]+)*)*)?\\.[a-z0-9]+$"

_examples: {
	id:    #Identifier & "1"
	idPub: #Identifier & "book-smith-2020"
	dt:    #DateTimeIdentifier & "20261129T213200"
	dtSt: #DateTimeIdentifierStruct & {
		year:   2026
		month:  11
		day:    29
		hour:   21
		minute: 32
		second: 0
	}
	title: #TitleSlug & "job-photos"
	kw:    #Keyword & "journal"
	kws:   #KeywordsString & "journal_emacs"
	file:  #FileName & "20261129T213200--job-photos__journal.org"
	sig:   #FileName & "20261129T000000==2264--journal__journal.org"
	plain: #FileName & "20261129T213200--untitled.org"
	num:   #FileName & "@@1--untitled.org"
	st: #FileNameStruct & {
		identifier: "20261129T213200"
		title:      "job-photos"
		keywords: ["journal", "emacs"]
		extension: "org"
	}
	stNum: #FileNameStruct & {
		identifier: "1"
		title:      "untitled"
		keywords: []
		extension: "org"
	}
}
