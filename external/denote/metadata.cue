package denote

// Canonical Denote note metadata (the values Denote stores, not a
// file-type encoding).
// https://protesilaos.com/emacs/denote
//
// Denote's Lisp and filename components use these names. File-type
// front matter maps onto them (Org `filetags` and Markdown `tags` are
// both `keywords`). Those wire names and syntaxes are not in this
// module.

#MetadataFieldName:
	"identifier" |
	"title" |
	"date" |
	"keywords" |
	"signature"

#Metadata: {
	identifier: #Identifier
	title:      string
	date?:      string
	keywords: [...#Keyword]
	signature?: #Signature
}

_examples: {
	meta: #Metadata & {
		identifier: "20261129T213200"
		title:      "Job photos"
		keywords: ["journal", "emacs"]
	}
	metaNum: #Metadata & {
		identifier: "1"
		title:      "Untitled"
		keywords: []
	}
	metaSigned: #Metadata & {
		identifier: "20261129T000000"
		title:      "Journal"
		keywords: ["journal"]
		signature: "2264"
	}
}
