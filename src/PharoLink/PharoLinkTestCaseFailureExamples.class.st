Class {
	#name : #PharoLinkTestCaseFailureExamples,
	#superclass : #Object,
	#category : #'PharoLink-Examples'
}

{ #category : #examples }
PharoLinkTestCaseFailureExamples >> failureWithFrames [
	<gtExample>
	| trace failure entry |
	trace := String
			streamContents: [ :stream | 
				stream
					nextPutAll: '2026-12-09T08:26:11Z';
					cr;
					nextPutAll: 'Pharo Image: Example';
					cr;
					cr;
					nextPutAll: 'ExampleClass>>exampleMethod';
					cr;
					nextPutAll: 'Receiver: an ExampleClass';
					cr;
					cr;
					cr;
					nextPutAll: 'NextClass>>nextMethod';
					cr;
					nextPutAll: 'Receiver: a NextClass';
					cr ].
	failure := PharoLinkTestCaseFailure new
			initializeTestCaseClassName: #ExampleClass selector: #exampleMethod;
			primaryException: (PharoLinkException new
					exceptionClassName: 'AssertionFailure';
					exceptionMessageText: 'Example failure';
					exceptionTrace: trace;
					yourself);
			yourself.
	entry := (GtPharoDebugLogInspector new string: failure exceptionTrace)
			parseLogEntries first.
	self assert: entry frames size equals: 1.
	^ failure
]
