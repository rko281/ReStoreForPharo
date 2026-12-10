Extension { #name : 'SSWDBProxy' }

{ #category : '*SSW ReStore Tests' }
SSWDBProxy >> _dbProxyReStorePrePreempt [

	reStore hasTransaction ifFalse: [reStore beginDumbTransaction].
	self _swap.
	^nil
]
