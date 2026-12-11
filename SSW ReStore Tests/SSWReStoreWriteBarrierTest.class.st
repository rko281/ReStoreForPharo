Class {
	#name : 'SSWReStoreWriteBarrierTest',
	#superclass : 'SSWReStoreAbstractQueryTest',
	#category : 'SSW ReStore Tests',
	#package : 'SSW ReStore Tests'
}

{ #category : 'running' }
SSWReStoreWriteBarrierTest >> createTestData [

	super createTestData.

	reStore evaluateAsTransaction: [self john address: (SimpleAddress new postcode: 'J1 1JJ')]
]

{ #category : 'accessing' }
SSWReStoreWriteBarrierTest >> johnSwapped [

	| john |

	john := self johnUnswapped.
	john surname.
	self verifyProxyStatePostSwap: john.
	^john
]

{ #category : 'accessing' }
SSWReStoreWriteBarrierTest >> johnUnswapped [

	| john |

	reStore simulateReconnect.

	john := self john.
	self verifyProxyStatePreSwap: john.
	^john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testFetchedAndSwappedObjectsAreDirty [

	"Verify objects recovered via a DNU are marked dirty on swap"

	| address |

	reStore simulateReconnect.

	address := self john address.
	self verifyProxyStatePreSwap: address.
	self assert: address _proxiedObject isNil.

	self assert: address postcode equals: 'J1 1JJ'.
	self verifyProxyStatePostSwap: address.

	"Verify the swap state is preserved but the dirty state is cleared following a transaction"
	reStore evaluateAsTransaction: [].
	self verifyProxyStatePostTransaction: address
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testNonPersistentObjectImmutability [

	"Ensure non persistent objects have standard immutability respected"

	| person |

	person := SimplePerson new firstName: 'John'.
	person isImmutable: true.
	self should: [person firstName: 'Dave'] raise: ModificationForbidden.
	self assert: person firstName equals: 'John'
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testProxyStatePostRefresh [

	"Verify refreshed objects are in the expected state post-refresh"

	| john |

	reStore simulateReconnect.

	john := self john.
	john refresh.

	self verifyProxyStatePostRefresh: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testProxyStatePostTransactionlessCommit [

	"Verify committed objects are in the expected state post-commit (transactionless model)"

	| john |

	reStore simulateReconnect.

	john := self john.
	john surname: 'Smythe'.
	john store.

	self verifyProxyStatePostCommit: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testProxyStatePostTransactionlessRollback [

	"Verify rolled-back objects are in the expected state post-rollback (transactionless model)"

	| john |

	reStore simulateReconnect.

	john := self john.
	john surname: 'Smythe'.
	john rollback.

	self verifyProxyStatePostRollback: john.
	self assert: john surname equals: 'Smith'
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testQueriedObjectsAreDirty [

	"Verify objects recovered via a query (i.e. proxied but with the actual object already in place) are marked dirty on swap"

	| john proxy |

	reStore simulateReconnect.

	john := self john.
	self verifyProxyStatePreSwap: john.
	self deny: john _proxiedObject isNil.

	self assert: john firstName equals: 'John'.
	self verifyProxyStatePostSwap: john.

	"Verify the swap state is preserved but the dirty state is cleared following a transaction"
	reStore evaluateAsTransaction: [].
	self verifyProxyStatePostTransaction: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testSwappedProxyStatePostEmptyTransactionCommit [

	"Verify committed swapped proxies are in the expected state post-commit even when unchanged (transaction model)"

	| john |

	reStore simulateReconnect.

	john := self johnSwapped.
	reStore evaluateAsTransaction: [john surname].

	self verifyProxyStatePostCommit: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testSwappedProxyStatePostEmptyTransactionRollback [

	"Verify rolled-back unswapped proxies are in the expected state post-rollback even when unchanged (transaction model)"

	| john |

	reStore simulateReconnect.

	john := self johnSwapped.
	reStore beginTransaction.
	john firstName.
	reStore rollbackTransaction.

	"Since the object had no changes it wasn't actually rolled back during the transaction, si it will be in the standard post-transaction state.
	Note this is different to the transactionless model where an explicity rollback of the proxy effectively marks it as 'changed' "
	self verifyProxyStatePostTransaction: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testSwappedProxyStatePostEmptyTransactionlessCommit [

	"Verify committed swapped proxies are in the expected state post-commit even when unchanged (transactionless model)"

	| john |

	reStore simulateReconnect.

	john := self johnSwapped.
	john store.

	self verifyProxyStatePostCommit: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testSwappedProxyStatePostEmptyTransactionlessRollback [

	"Verify rolled-back unswapped proxies are in the expected state post-rollback even when unchanged (transactionless model)"

	| john |

	reStore simulateReconnect.

	john := self johnSwapped.
	john rollback.

	self verifyProxyStatePostRollback: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testSwappedProxyStatePostTransactionCommit [

	"Verify committed swapped proxies are in the expected state post-commit (transaction model)"

	| john |

	john := self johnSwapped.
	reStore evaluateAsTransaction: [john surname: 'Smythe'].

	self verifyProxyStatePostCommit: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testSwappedProxyStatePostTransactionRollback [

	"Verify rolled-back swapped proxies are in the expected state post-rollback (transaction model)"

	| john |

	john := self johnSwapped.
	reStore beginTransaction.
	john surname: 'Smythe'.
	reStore rollbackTransaction.

	self verifyProxyStatePostRollback: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testUnstoreWriteBarrier [

	"Ensure unstored objects are left mutable and their proxy holds an appropriate SSWDBDeletedObject"

	| john address postcode johnProxy addressProxy |

	john := self john.
	address := john address.
	postcode := address postcode.
	johnProxy := john _dbProxyIn: reStore.
	addressProxy := address _dbProxyIn: reStore.

	self assert: john isImmutable.
	self assert: address isImmutable.

	self assert: john unstore.

	self deny: john isPersistent.
	self deny: address isPersistent.
	self deny: john isImmutable.
	self deny: address isImmutable.
	self deny: (reStore transaction swappedProxiesMap includesKey: john).
	self deny: (reStore transaction swappedProxiesMap includesKey: address). 

	self assert: johnProxy _proxiedObject class equals: SSWDBDeletedObject.
	self assert: johnProxy _proxiedObject deletedObjectClass equals: john class.
	self assert: johnProxy _proxiedObject _id equals: johnProxy _id.
	self assert: addressProxy _proxiedObject class equals: SSWDBDeletedObject.
	self assert: addressProxy _proxiedObject _id equals: addressProxy _id.

	self assert: john address identicalTo: address.
	self assert: address postcode equals: postcode
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testUnswappedProxyStatePostEmptyTransactionCommit [

	"Verify committed unswapped proxies are in the expected state post-commit even when unchanged (transaction model)"

	| john |

	reStore simulateReconnect.

	john := self johnUnswapped.
	reStore evaluateAsTransaction: [john surname].

	self verifyProxyStatePostCommit: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testUnswappedProxyStatePostEmptyTransactionRollback [

	"Verify rolled-back unswapped proxies are in the expected state post-rollback even when unchanged (transaction model)"

	| john |

	reStore simulateReconnect.

	john := self johnUnswapped.
	reStore beginTransaction.
	john firstName.
	reStore rollbackTransaction.

	self verifyProxyStatePostRollback: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testUnswappedProxyStatePostEmptyTransactionlessCommit [

	"Verify committed unswapped proxies are in the expected state post-commit even when unchanged (transactionless model)"

	| john |

	reStore simulateReconnect.

	john := self johnUnswapped.
	john store.

	self verifyProxyStatePostCommit: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testUnswappedProxyStatePostEmptyTransactionlessRollback [

	"Verify rolled-back unswapped proxies are in the expected state post-rollback even when unchanged (transactionless model)"

	| john |

	reStore simulateReconnect.

	john := self johnUnswapped.
	john rollback.

	self verifyProxyStatePostRollback: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testUnswappedProxyStatePostTransactionCommit [

	"Verify committed unswapped proxies are in the expected state post-commit (transaction model)"

	| john |

	john := self johnUnswapped.
	reStore evaluateAsTransaction: [john surname: 'Smythe'].

	self verifyProxyStatePostCommit: john
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testUnswappedProxyStatePostTransactionRollback [

	"Verify rolled-back unswapped proxies are in the expected state post-rollback (transaction model)"

	| john |

	john := self johnUnswapped.
	reStore beginTransaction.
	john surname: 'Smythe'.
	reStore rollbackTransaction.

	self verifyProxyStatePostRollback: john
]

{ #category : 'helpers' }
SSWReStoreWriteBarrierTest >> verifyProxyStatePostCommit: aProxiedObject [

	"Verify committed objects are in the expected state post-commit (same as the standard post-transaction state)"

	self verifyProxyStatePostTransaction: aProxiedObject
]

{ #category : 'helpers' }
SSWReStoreWriteBarrierTest >> verifyProxyStatePostRefresh: aProxy [

	"Same as post-rollback state"

	^self verifyProxyStatePostRollback: aProxy
]

{ #category : 'helpers' }
SSWReStoreWriteBarrierTest >> verifyProxyStatePostRollback: aProxy [

	"Private - Verify rolled-back objects are in the expected state post-rollback, i.e. unswapped"

	self verifyProxyStatePreSwap: aProxy
]

{ #category : 'helpers' }
SSWReStoreWriteBarrierTest >> verifyProxyStatePostSwap: aProxiedObject [

	"Private - Verify committed objects are in the expected state post-swap:
	 - swapped
	 - write-barrier disarmed
	 - dirty"

	| proxy |

	self deny: aProxiedObject isDBProxy.
	proxy := aProxiedObject _dbProxyIn: reStore.
	self assert: proxy _isSwapped.
	self deny: proxy _isWriteBarrierArmed.
	self assert: proxy _isDirty
]

{ #category : 'helpers' }
SSWReStoreWriteBarrierTest >> verifyProxyStatePostTransaction: aProxiedObject [

	"Private - Verify committed objects are in the expected state after a transaction in which they were either uninvolved or committed:
	 - swapped
	 - write-barrier armed
	 - non-dirty"

	| proxy |

	self deny: aProxiedObject isDBProxy.
	proxy := aProxiedObject _dbProxyIn: reStore.
	self assert: proxy _isSwapped.
	self assert: proxy _isWriteBarrierArmed.
	self deny: proxy _isDirty
]

{ #category : 'helpers' }
SSWReStoreWriteBarrierTest >> verifyProxyStatePreSwap: aProxy [

	"Private - Verify rolled-back objects are in the expected state before being swapped:
	 - proxied
	 - unswapped
	 - write-barrier disarmed
	 - non-dirty"

	self assert: aProxy isDBProxy.
	self deny: aProxy _isSwapped.
	self deny: aProxy _isWriteBarrierArmed.
	self deny: aProxy _isDirty
]
