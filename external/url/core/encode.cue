package core

import (
	"encoding/hex"
	"list"
	"strings"
)

// Percent-encoding constructors (RFC 3986 §2.1), `#QueryFromMap`,
// `#EncodeFragment`, and `#URLFromStruct`.
// https://www.rfc-editor.org/rfc/rfc3986#section-2.1
//
// Lexical types in this package (`#Segment`, `#Path`, `#URL`, …) match
// already-encoded strings. These constructors take *unencoded* input and
// produce encoded output. `%` in the input is a literal and becomes `%25`.
//
// Not a decoder. Not application/x-www-form-urlencoded (space is `%20`,
// not `+`). Not a URL parser.

// Extra characters a path segment may leave unencoded (RFC 3986 §3.3
// pchar without pct-encoded): sub-delims / ":" / "@". `/` is not included.
_segmentAllow: "!$&'()*+,;=:@"

// Query and fragment (RFC 3986 §3.4, §3.5) also allow "/" and "?".
_fragmentAllow: "\(_segmentAllow)/?"

// Percent-encode `in`. Unreserved characters (RFC 3986 §2.3: ALPHA /
// DIGIT / "-" / "." / "_" / "~") are left as-is. Every other octet
// becomes `%` HEXDIG HEXDIG in uppercase. `allow` is extra characters
// to leave unencoded (not a regex).
#PercentEncode: {
	in:    string
	allow: string | *""
	out: strings.Join([
		for i, _ in strings.Runes(in) {
			let ch = strings.SliceRunes(in, i, i+1)
			let keep = ch =~ "^\(_unreservedPattern)$" || strings.Contains(allow, ch)
			let h = strings.ToUpper(hex.Encode(ch))
			let pct = strings.Join([
				for j in list.Range(0, len(h)/2, 1) {
					"%" + strings.SliceRunes(h, j*2, j*2+2)
				},
			], "")
			[if keep {ch}, if !keep {pct}][0]
		},
	], "")
}

// Encode one path segment so it is safe to join with `/`.
// `/` becomes `%2F`. Unreserved, sub-delims, `:`, and `@` are kept.
#EncodeSegment: #PercentEncode & {
	allow: _segmentAllow
	out:   #Segment
}

// Encode a fragment (RFC 3986 §3.5). Unreserved, sub-delims, `:`, `@`,
// `/`, and `?` are kept. Space becomes `%20`. Not path parts.
#EncodeFragment: #PercentEncode & {
	allow: _fragmentAllow
	out:   #Fragment
}

// Construct a path from unencoded parts. Each part is encoded as a
// segment and joined with `/`. `rooted` (default true) prefixes `/`;
// an empty rooted path is `/`.
#PathFromParts: {
	parts:  #PathParts
	rooted: bool | *true
	_encodedParts: [for p in parts {(#EncodeSegment & {in: p}).out}]
	_joined: strings.Join(_encodedParts, "/")
	out: #Path & [
		if rooted && _joined == "" {"/"},
		if rooted && _joined != "" {"/" + _joined},
		if !rooted {_joined},
	][0]
}

// Construct an encoded query from unencoded fields. Names are sorted.
// Empty map is the empty string (no `?`).
#QueryFromMap: {
	fields: #QueryMap
	_keys: list.Sort([for k, _ in fields {k}], list.Ascending)
	out: #Query & strings.Join([
		for k in _keys {
			(#PercentEncode & {in: k}).out + "=" + (#PercentEncode & {in: fields[k]}).out
		},
	], "&")
}

// Build an encoded URL string from `#URLStruct` fields.
// `path` is unencoded parts; `query` is an unencoded map; `fragment`
// is an unencoded string.
//
// Omitted `host` means no authority. Empty `host` (`""`) is an empty
// host, e.g. `file:///home/x`. When `host` is set, a non-empty path
// is rooted.
#URLFromStruct: {
	scheme:   #Scheme | *""
	userinfo: #UserInfo | *""
	host:     *null | #Host
	port:     #Port | *""
	path: #PathParts | *[]
	query: #QueryMap | *{}
	fragment: string | *""

	_schemePart: [
		if scheme != "" {scheme + ":"},
		if scheme == "" {""},
	][0]
	_userinfoPart: [
		if userinfo != "" {userinfo + "@"},
		if userinfo == "" {""},
	][0]
	_portPart: [
		if port != "" {":" + port},
		if port == "" {""},
	][0]
	_authority: [
		if host != null {"//" + _userinfoPart + host + _portPart},
		if host == null {""},
	][0]
	_pathStr: [
		if len(path) == 0 {""},
		if len(path) > 0 && host != null {
			(#PathFromParts & {parts: path, rooted: true}).out
		},
		if len(path) > 0 && host == null {
			(#PathFromParts & {parts: path, rooted: false}).out
		},
	][0]
	_queryStr: (#QueryFromMap & {fields: query}).out
	_queryPart: [
		if _queryStr == "" {""},
		if _queryStr != "" {"?" + _queryStr},
	][0]
	_fragPart: [
		if fragment != "" {"#" + (#EncodeFragment & {in: fragment}).out},
		if fragment == "" {""},
	][0]
	out: #URL & (_schemePart + _authority + _pathStr + _queryPart + _fragPart)
}

_examples: {
	pctSlash: #PercentEncode & {in: "/", out: "%2F"}
	pctSpace: #PercentEncode & {in: "a b", out: "a%20b"}
	pctKeep: #PercentEncode & {in: "Aa0-._~", out: "Aa0-._~"}
	pctPct: #PercentEncode & {in: "%", out: "%25"}
	pctUTF8: #PercentEncode & {in: "é", out: "%C3%A9"}
	pctAllow: #PercentEncode & {in: "a/b", allow: "/", out: "a/b"}
	pctEmpty: #PercentEncode & {in: "", out: ""}

	segSlash: #EncodeSegment & {in: "foo/bar", out: "foo%2Fbar"}
	segSub: #EncodeSegment & {in: "a@b:c&d=e", out: "a@b:c&d=e"}
	segQuery: #EncodeSegment & {in: "a?b#c", out: "a%3Fb%23c"}
	segEmpty: #EncodeSegment & {in: "", out: ""}

	pathSlash: #PathFromParts & {
		parts: ["foo", "bar/baz"]
		out: "/foo/bar%2Fbaz"
	}
	pathRel: #PathFromParts & {
		parts: ["foo", "bar"]
		rooted: false
		out:    "foo/bar"
	}
	pathRoot: #PathFromParts & {
		parts: []
		out: "/"
	}
	pathEmptyRel: #PathFromParts & {
		parts: []
		rooted: false
		out:    ""
	}
	pathSpace: #PathFromParts & {
		parts: ["a b", "c"]
		out: "/a%20b/c"
	}
	pathEmptySeg: #PathFromParts & {
		parts: ["", "foo"]
		out: "//foo"
	}

	qOne: #QueryFromMap & {fields: {foo: "1"}, out: "foo=1"}
	qTwo: #QueryFromMap & {fields: {foo: "1", bar: "2"}, out: "bar=2&foo=1"}
	qSp: #QueryFromMap & {fields: {q: "a b"}, out: "q=a%20b"}
	qEnc: #QueryFromMap & {fields: {q: "a=b&c"}, out: "q=a%3Db%26c"}
	qEmpty: #QueryFromMap & {fields: {}, out: ""}

	fragKeep: #EncodeFragment & {in: "section-2", out: "section-2"}
	fragSp: #EncodeFragment & {in: "sec 2", out: "sec%202"}
	fragPath: #EncodeFragment & {in: "/foo/bar", out: "/foo/bar"}

	urlSlash: #URLFromStruct & {
		scheme: "https"
		host:   "example.com"
		path: ["foo", "bar/baz"]
		out: "https://example.com/foo/bar%2Fbaz"
	}
	urlSpace: #URLFromStruct & {
		scheme: "https"
		host:   "example.com"
		path: ["a b", "c"]
		out: "https://example.com/a%20b/c"
	}
	urlAll: #URLFromStruct & {
		scheme: "https"
		host:   "example.com"
		port:   "443"
		path: ["repo", "feat/x"]
		query: {foo: "1"}
		fragment: "bar"
		out:      "https://example.com:443/repo/feat%2Fx?foo=1#bar"
	}
	urlSSH: #URLFromStruct & {
		scheme:   "ssh"
		userinfo: "git"
		host:     "github.com"
		path: ["salotz", "yerk.git"]
		out: "ssh://git@github.com/salotz/yerk.git"
	}
	urlFile: #URLFromStruct & {
		scheme: "file"
		host:   ""
		path: ["home", "salotz", "src", "yerk.git"]
		out: "file:///home/salotz/src/yerk.git"
	}
	urlRel: #URLFromStruct & {
		path: ["foo", "bar/baz"]
		query: {v: "1"}
		out: "foo/bar%2Fbaz?v=1"
	}
	urlQuery: #URLFromStruct & {
		scheme: "https"
		host:   "example.com"
		path: ["search"]
		query: {q: "a b", sort: "name"}
		fragment: "sec 2"
		out:      "https://example.com/search?q=a%20b&sort=name#sec%202"
	}
	urlHostOnly: #URLFromStruct & {
		scheme: "https"
		host:   "example.com"
		out:    "https://example.com"
	}
}
