package schemas

// salotz.038_key-chords — canonical chord strings.
// Prose: ../README.md

#Modifier: "Super" | "Hyper" | "Ctrl" | "Alt" | "Shift"

#NamedKey:
	"Return" | "Escape" | "Space" | "Tab" | "Backspace" | "Delete" |
	"Insert" | "Home" | "End" | "PageUp" | "PageDown" |
	"Left" | "Right" | "Up" | "Down" |
	"Menu" | "Print" | "Pause" | "CapsLock" |
	"Plus" | "Minus" | "Equal" | "Comma" | "Period" | "Slash" |
	"Semicolon" | "Quote" | "Backslash" | "Grave" |
	"BracketLeft" | "BracketRight"

#LetterKey: string & =~"^[A-Z]$"

#DigitKey: string & =~"^[0-9]$"

#FunctionKey: string & =~"^F([1-9]|1[0-9]|2[0-4])$"

#Key: #LetterKey | #DigitKey | #FunctionKey | #NamedKey

// Parsed form. modifiers are unique and in canonical order.
#ChordStruct: {
	modifiers: [...#Modifier]
	key:       #Key
}

// Wire form. Last token is the key. Does not enforce modifier order;
// emitters MUST use Super, Hyper, Ctrl, Alt, Shift.
#Chord: string & =~"^((Super|Hyper|Ctrl|Alt|Shift)\\+)*([A-Z]|[0-9]|F([1-9]|1[0-9]|2[0-4])|Return|Escape|Space|Tab|Backspace|Delete|Insert|Home|End|PageUp|PageDown|Left|Right|Up|Down|Menu|Print|Pause|CapsLock|Plus|Minus|Equal|Comma|Period|Slash|Semicolon|Quote|Backslash|Grave|BracketLeft|BracketRight)$"

_examples: {
	letter:  #Chord & "T"
	ctrlT:   #Chord & "Ctrl+T"
	kitty:   #Chord & "Super+Ctrl+T"
	slot:    #Chord & "Super+1"
	fn:      #Chord & "Alt+F4"
	del:     #Chord & "Ctrl+Alt+Delete"
	space:   #Chord & "Super+Space"
	structK: #ChordStruct & {
		modifiers: ["Super", "Ctrl"]
		key:       "T"
	}
}
