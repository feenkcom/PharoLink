"
I show how LanguageLink messages are read and written.
A message arrives as MsgPack or as JSON from Python, JavaScript or another Pharo, so the keys and values of a message are Strings: messages are read and built with String keys, and the values from the wire are compared with Strings.
"
Class {
	#name : #LanguageLinkMessageExamples,
	#superclass : #Object,
	#category : #'PharoLink-Examples'
}

{ #category : #examples }
LanguageLinkMessageExamples >> callbackMessageFromJson [
	"A callback as the HTTP broker reads it: NeoJSONReader answers a Dictionary with String keys"
	<gtExample>
	<return: #LanguageLinkCallbackMessage>
	| dictionary message |
	dictionary := NeoJSONReader fromString: '{"type":"CALLBACK","commandId":"c1","observerId":"o1","value":42,"__sync":"s1"}'.
	self assert: (PharoLinkAbstractMessageBroker new resolveMessageFromType: (dictionary at: 'type')) equals: LanguageLinkCallbackMessage.
	message := LanguageLinkCallbackMessage decodeFrom: dictionary.
	self assert: message commandId equals: 'c1'.
	self assert: message observerId equals: 'o1'.
	self assert: message value equals: 42.
	^ message
]

{ #category : #examples }
LanguageLinkMessageExamples >> enqueueMessageForTheWire [
	"A message built in the image has String keys, and reads the same after a MsgPack round trip"
	<gtExample>
	<return: #Dictionary>
	| dictionary decoded |
	dictionary := (LanguageLinkEnqueueCommandMessage
		commandId: 'c1'
		statements: '6 * 7'
		bindings: { #x -> 1 } asDictionary) encode.
	self assert: (dictionary at: 'commandId') equals: 'c1'.
	self assert: (dictionary at: 'statements') equals: '6 * 7'.
	decoded := MpDecoder decode: (MpEncoder encode: dictionary).
	self assert: (decoded at: 'type') equals: 'ENQUEUE'.
	self assert: (decoded at: 'statements') equals: '6 * 7'.
	self assert: ((decoded at: 'bindings') at: 'x') equals: 1.
	^ dictionary
]

{ #category : #examples }
LanguageLinkMessageExamples >> serializedObjectFromJson [
	"An object sent by value: the registry reads its class name and its serialized form with String keys, and compares the class name from the wire with the class of the object by content"
	<gtExample>
	<return: #Point>
	| json point |
	json := NeoJSONWriter toString: {
		'__class__' -> 'Point'.
		'__serialized__' -> (LeJsonV4 uniqueInstance serialize: 3 @ 4) } asDictionary.
	point := LanguageLinkObjectRegistry new
		resolveEncodedObject: (NeoJSONReader fromString: json)
		ifAbsent: [ nil ].
	self assert: point equals: 3 @ 4.
	^ point
]
