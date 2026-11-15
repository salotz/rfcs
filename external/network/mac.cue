package network

import "strings"

// 48-bit MAC / EUI-48 textual forms.
// https://www.rfc-editor.org/rfc/rfc7042
//
// `#MACStruct.octets` is the conversion hub. Encodings on the struct
// are derived from those six octets. This is not a string parser.
//
// `#MAC` is the inventory form: IETF colon separators, lowercase
// (`aa:bb:cc:dd:ee:ff`). RFC 7042’s IETF examples are colon-separated
// and case-insensitive; this module picks lowercase. IEEE 802 text
// uses uppercase hyphens. Cisco IOS uses three dotted groups.
//
// Not an IP, not a Linux interface name, not EUI-64, not bit-reversed
// (RFC 2469). Locally administered and multicast addresses are still
// valid `#MAC` values.

#Octet: string & =~"^[0-9a-f]{2}$"

#Octets: [#Octet, #Octet, #Octet, #Octet, #Octet, #Octet]

_octet:     "[0-9a-f]{2}"
_IEEEOctet: "[0-9A-F]{2}"

// IETF / Unix colon form, lowercase. Inventory wire type.
#MAC: string & =~"^(\(_octet):){5}\(_octet)$"

#IETF: #MAC

// IEEE 802 hyphen form, uppercase.
#IEEE: string & =~"^(\(_IEEEOctet)-){5}\(_IEEEOctet)$"

// Cisco IOS dotted form, lowercase.
#Cisco: string & =~"^(\(_octet)){2}\\.(\(_octet)){2}\\.(\(_octet)){2}$"

// 12 lowercase hex digits, no separators.
#Hex: string & =~"^(\(_octet)){6}$"

#Unspecified: #MAC & "00:00:00:00:00:00"
#Broadcast:   #MAC & "ff:ff:ff:ff:ff:ff"

// Six octets in. Encodings out. Extra fields are closed.
#MACStruct: {
	octets: #Octets

	ietf: strings.Join(octets, ":") & #MAC
	ieee: strings.ToUpper(strings.Join(octets, "-")) & #IEEE
	cisco: strings.Join([
		octets[0] + octets[1],
		octets[2] + octets[3],
		octets[4] + octets[5],
	], ".") & #Cisco
	hex: strings.Join(octets, "") & #Hex
}

_examples: {
	octet:  #Octet & "5e"
	mac:    #MAC & "00:00:5e:00:53:00"
	ietf:   #IETF & "00:00:5e:00:53:00"
	ieee:   #IEEE & "00-00-5E-00-53-00"
	cisco:  #Cisco & "0000.5e00.5300"
	hex:    #Hex & "00005e005300"
	unspec: #Unspecified
	bcast:  #Broadcast

	doc: #MACStruct & {
		octets: ["00", "00", "5e", "00", "53", "00"]
	}

	docUnifies: doc & {
		ietf:  "00:00:5e:00:53:00"
		ieee:  "00-00-5E-00-53-00"
		cisco: "0000.5e00.5300"
		hex:   "00005e005300"
	}
}
