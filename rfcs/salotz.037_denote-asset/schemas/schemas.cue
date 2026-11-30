package schemas

import (
	denote   "protesilaos.com/denote:denote"
	dirshape "salotz.info/rfcs/033_dirshape:schemas"
)

// salotz.037_denote-asset: sidecars, file assets, directory assets.
// Prose: ../README.md
//
// Absent `_meta.toml` means type folder.
// `_meta.toml` is required for every type other than folder.

#AssetType: "collection" | "folder"

// Decoded `_meta.toml`. Extra keys are allowed and ignored by v1 tools.
#AssetMeta: {
	type: #AssetType
	...
}

#MetaFileName:    "_meta.toml"
#ReadmeFileName:  "README.md"
#TypedReadmeName: "_README.md"

// Denote file name without extension (directory asset basename).
// Title required. No signature. Keywords optional. No type keyword.
// Datetime identifiers may omit `@@`; other identifiers use `@@`.
#DirectoryName: string & =~"^((@@[A-Za-z0-9+]+(?:[-_][A-Za-z0-9+]+)*)|[0-9]{8}T[0-9]{6})--[a-z0-9]+(-[a-z0-9]+)*(__[a-z0-9]+(-[a-z0-9]+)*(?:_[a-z0-9]+(-[a-z0-9]+)*)*)?$"

#DirectoryNameStruct: {
	identifier: denote.#Identifier
	title:      denote.#TitleSlug
	keywords:   [...denote.#Keyword]
}

// Sidecar directory basename is exactly the parent note identifier.
#SidecarName: denote.#Identifier

// Collection bag member `N.ext`. Unpadded preferred; leading zeros still parse.
#MemberName: string & =~"^0*[1-9][0-9]*\\.[A-Za-z0-9]+$"

#MemberOrdinal: int & >=1

#CollectionMember: {
	ordinal:   #MemberOrdinal
	extension: denote.#Extension
}

// Injected root = sidecar directory (`IDENTIFIER/`).
#SidecarLayoutSpec: dirshape.#LayoutSpec & {
	entries: {
		fileAssets: {
			name:     "*"
			match:    "glob"
			kind:     "file"
			presence: "optional"
		}
		directoryAssets: {
			name:     "*/"
			match:    "glob"
			kind:     "directory"
			presence: "optional"
		}
	}
}

// Injected root = directory asset (`IDENTIFIER--title/`).
// Meta optional: missing means folder.
#DirectoryAssetLayoutSpec: dirshape.#LayoutSpec & {
	entries: {
		meta: {
			name:     #MetaFileName
			presence: "optional"
		}
		readme: {
			name:     #ReadmeFileName
			presence: "optional"
		}
		typedReadme: {
			name:     #TypedReadmeName
			presence: "optional"
		}
	}
}

// Injected root = collection directory. Members are `N.ext` only.
#CollectionLayoutSpec: dirshape.#LayoutSpec & {
	entries: {
		meta: {
			name:     #MetaFileName
			presence: "required"
		}
		readme: {
			name:     #ReadmeFileName
			presence: "optional"
		}
		typedReadme: {
			name:     #TypedReadmeName
			presence: "optional"
		}
		members: {
			name:     "[0-9]*.*"
			match:    "glob"
			presence: "optional"
		}
	}
}

// Injected root = folder directory. Interior is otherwise unconstrained.
#FolderLayoutSpec: dirshape.#LayoutSpec & {
	entries: {
		meta: {
			name:     #MetaFileName
			presence: "optional"
		}
		readme: {
			name:     #ReadmeFileName
			presence: "optional"
		}
		typedReadme: {
			name:     #TypedReadmeName
			presence: "optional"
		}
	}
}

_examples: {
	metaCol: #AssetMeta & {type: "collection"}
	metaFol: #AssetMeta & {type: "folder"}
	dir:     #DirectoryName & "20261129T213210--job-photos"
	dirNum:  #DirectoryName & "@@1--job-photos"
	side:    #SidecarName & "20261129T213200"
	sideN:   #SidecarName & "1"
	mem:     #MemberName & "1.heic"
	pad:     #MemberName & "01.jpg"
	note:    denote.#FileName & "20261129T213250--clip-excerpt__document.txt"
	col:     #CollectionLayoutSpec
	fol:     #FolderLayoutSpec
	sideL:   #SidecarLayoutSpec
}
