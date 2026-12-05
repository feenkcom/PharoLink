Class {
	#name : #PharoLinkTestCaseAnnouncement,
	#superclass : #PharoLinkTestAnnouncement,
	#instVars : [
		'testCaseSelector',
		'testCaseStartTimestamp',
		'testCaseClassName'
	],
	#category : #'PharoLink-Test-Runner'
}

{ #category : #accessing }
PharoLinkTestCaseAnnouncement class >> checkClassNameFor: aName [
	"Answer the class name of a check with the kind of the name of the class: a Symbol, but a String for a metaclass
	('Foo class', Metaclass>>#name), as in the check names made in the image (GtRrExamplesTask>>#checkNames, GtExample>>#checkName)"

	^ aName
		ifNotNil: [ (aName includes: Character space)
				ifTrue: [ aName asString ]
				ifFalse: [ aName asSymbol ] ]
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement class >> className: classNameSymbol selector: selectorSymbol [

	^ self new
		  initializeTestCaseClassName: classNameSymbol
		  selector: selectorSymbol
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement class >> isAbstract [

	^ self == PharoLinkTestCaseAnnouncement
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement class >> leFromJsonV4Dictionary: aDictionary [
	"The class name and the selector are identifiers: JSON answers them as Strings.
	The class name keeps the kind of the name of the class, see #checkClassNameFor:"

	^ self new
		initializeTestCaseClassName: (aDictionary at: #testCaseClass
				ifPresent: [ :aName | self checkClassNameFor: aName ]
				ifAbsent: [ ])
			selector: (aDictionary at: #testCaseSelector
							ifPresent: [ :symbol | symbol asSymbol]
							ifAbsent: [ ]);
		testCaseStartTimestamp: (aDictionary at: #testCaseStartTimestamp ifAbsent: []); 
		yourself
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement class >> leJsonV4AddMappingsTo: aJsonMapping [

	aJsonMapping
		mapProperty: #testCaseClass
			getter: [ :object | object testCaseClassName ]
			setter: [ :object :value | 
				self error: 'Cannot set it, use leFromJsonV4Dictionary' ];
		mapProperty: #testCaseSelector
			getter: [ :object | object testCaseSelector ]
			setter: [ :object :value | 
				self error: 'Cannot set it, use leFromJsonV4Dictionary' ];
		mapProperty: #testCaseStartTimestamp
			getter: [ :object | object testCaseStartTimestamp ]
			setter: [ :object :value | 
				self error: 'Cannot set it, use leFromJsonV4Dictionary' ]

]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement class >> testCase: aTestCase [

	^ self new
		  initializeTestCaseClassName: aTestCase class name
		  selector: aTestCase selector
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> = anObject [

	anObject == self ifTrue: [ ^ true ].
	anObject class = self class ifFalse: [ ^ false ].
	^ testCaseClassName = anObject testCaseClassName and:
		[ testCaseSelector = anObject testCaseSelector ].
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> asTestCase [
	"Answer a test case matching the receiver"

	^ self testCaseClass new setTestSelector: testCaseSelector
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> checkName [
	"Answer the name as used by the RemoteRunner"

	^ testCaseClassName -> testCaseSelector
]

{ #category : #ui }
PharoLinkTestCaseAnnouncement >> gtActionInspectCheckFor: anAction [
	<gtAction>

	(testCaseClassName isNil or: [ testCaseSelector isNil ]) ifTrue: [ ^ anAction noAction ].

	^ anAction button
		label: 'View';
		action: [ :button | button phlow spawnObject: self method ].

]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> hash [

	^ testCaseClassName hash bitXor: testCaseSelector hash
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> identifierDescription [ 
	^String streamContents: [ :aStream |
		aStream
			nextPutAll: self testCaseClassName asString;
			nextPutAll: '>>#';
			nextPutAll: self testCaseSelector ] 
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> initializeTestCaseClassName: aClassName selector: aSelector [

	testCaseClassName := aClassName.
	testCaseSelector := aSelector.
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> isEnd [

	self subclassResponsibility
]

{ #category : #testing }
PharoLinkTestCaseAnnouncement >> isGtExample [

	^ ((self class environment classOrTraitNamed: testCaseClassName) lookupSelector: testCaseSelector asSymbol) isGTExampleMethod.
]

{ #category : #testing }
PharoLinkTestCaseAnnouncement >> isSUnitTestCase [
	| testClass |

	testClass := self class environment classOrTraitNamed: testCaseClassName.
	(testClass notNil and: [ testClass inheritsFrom: TestCase ]) ifFalse: [ ^ false ].
	^ (testCaseSelector beginsWith: 'test') and: [testCaseSelector numArgs isZero].
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> method [
	^ self testCaseClass lookupSelector: testCaseSelector.
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> printOn: aStream [

	aStream
		nextPutAll: self shortName;
		nextPut: Character space;
		nextPutAll: testCaseClassName asString;
		nextPutAll: '>>#';
		nextPutAll: testCaseSelector
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> providerClass [
	^ self testCaseClass
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> shortName [

	self subclassResponsibility
]

{ #category : #ui }
PharoLinkTestCaseAnnouncement >> summaryAttributes [
	"Answer a collection of key/value attributes that can simply be listed as a summary of the receiver"
	| method |

	method := String streamContents: [ :stream |
		stream
			<< (testCaseClassName
				ifNil: [ '<None>' ]
				ifNotNil: [ testCaseClassName ]);
			<< '>>';
			<< (testCaseSelector
				ifNil: [ '<None>' ]
				ifNotNil: [ testCaseSelector ]) ].
	^ OrderedCollection new
		add: 'Method:' -> method;
		add: 'Start Time:' -> testCaseStartTimestamp;
		yourself.
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> testCaseClass [
	| className |

	className := (testCaseClassName endsWith: ' class')
		ifTrue: [ testCaseClassName copyFrom: 1 to: testCaseClassName size - 6 ]
		ifFalse: [ testCaseClassName ].
	^ self class environment at: className asSymbol.
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> testCaseClassName [

	^ testCaseClassName
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> testCaseSelector [

	^ testCaseSelector
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> testCaseStartTimestamp [

	^ testCaseStartTimestamp
]

{ #category : #private }
PharoLinkTestCaseAnnouncement >> testCaseStartTimestamp: anObject [

	testCaseStartTimestamp := anObject
]

{ #category : #accessing }
PharoLinkTestCaseAnnouncement >> testName [
	"Answer the name as used by GtRrExplicitSUnitTask"

	^ testCaseClassName -> testCaseSelector
]
