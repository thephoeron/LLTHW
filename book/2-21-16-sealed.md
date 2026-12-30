<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">What Only the MOP Can Do</li>
</ol>

## Exercise 2.21.16

# What Only the MOP Can Do


The check on a field in the last exercise can be imitated, up to a point, without the MOP: an `:after` method on `initialize-instance` can look at a new object, and an `:around` method on a writer can look at a new value.  Neither of them is called when a program uses `slot-value`, though, and that's one promise you can't keep with ordinary methods.  There's another that you can't even begin to keep.

Every `match` that you write rests on a claim about the whole program: that these variants are all there are.  Variorum checks the claim against its own list, but a class can be given a new subclass at any time, from anywhere, by someone who has never heard of your list.  In ordinary CLOS, nobody asks the superclass.  Its methods are all about its instances, and making a subclass doesn't involve any instances, so there's no method you could write that would be called when it happens.

The MOP does ask.  You have been answering since Exercise 2.21.10: `validate-superclass` is called with the new class and each of its superclasses, and until now you have only used it to say yes.  With a method for a superclass of the metaclass `kind-class`, a type can say no to any class that isn't on its list, and *seal* itself.  A second method, on `allocate-instance`, which makes the empty object behind every new instance, refuses to make a message that isn't any particular kind of message.

Add to the end of `quiddity.lisp`:

```lisp
(defmethod c2mop:validate-superclass ((class data-class) (superclass kind-class))
  "Let CLASS inherit from SUPERCLASS only if SUPERCLASS lists it as one of its variants."
  (or (and (member (class-name class) (data-variants superclass)) t)
      (error "~S can't be a kind of ~S, which has ~:[no variants~;only the variants ~:*~{~S~^, ~}~]."
             (class-name class) (class-name superclass) (data-variants superclass))))

(defmethod allocate-instance :before ((class kind-class) &rest initargs)
  "Refuse to make an instance of a data type itself, instead of one of its variants."
  (declare (ignore initargs))
  (when (data-variants class)
    (error "~S isn't a variant, but a type whose variants are ~{~S~^, ~}."
           (class-name class) (data-variants class))))

```

The first few forms below use Variorum on its own, to show you what goes wrong.  Suppose that the Golden Rule's managers want their notices to be delivered along with Lazarus's mail.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "data.lisp")

(defdata mail
  (postcard sender)
  (parcel sender weight))

(defun postage (mail)
  "Return what it costs to send MAIL."
  (match mail
    ((postcard sender) (declare (ignore sender)) 1)
    ((parcel sender weight) (declare (ignore sender)) (* 2 weight))))

(defmethod initialize-instance :after ((parcel parcel) &key)
  (check-type (parcel-weight parcel) (real 0)))

(parcel "Jake" -3)

(defparameter *parcel* (parcel "Jake" 3))

(setf (slot-value *parcel* 'weight) "heavy")

(defclass notice (mail) ()
  (:metaclass data-class)
  (:documentation "Something nobody asked for."))

(typep (make-instance 'notice) 'mail)

(postage (make-instance 'notice))

(load "quiddity.lisp")

(defkind message
  "Something that arrives at Lazarus's house."
  (letter (sender string))
  (telegram (sender string) (cost (integer 0))))

(defclass eviction (message) ()
  (:metaclass kind-class))

(defclass eviction (message) ()
  (:metaclass data-class))

(defclass chain-letter (letter) ()
  (:metaclass kind-class))

(list (find-class 'eviction nil) (find-class 'chain-letter nil))

(make-instance 'message)

(defkind message
  "Something that arrives at Lazarus's house."
  (letter (sender string))
  (telegram (sender string) (cost (integer 0)))
  (eviction (issuer string)))

(eviction "the Manager")

(macroexpand-1 '(match message
                  ((letter from) from)
                  ((telegram from cost) (list from cost))))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "data.lisp")
T

* (defdata mail
    (postcard sender)
    (parcel sender weight))
MAIL

* (defun postage (mail)
    "Return what it costs to send MAIL."
    (match mail
      ((postcard sender) (declare (ignore sender)) 1)
      ((parcel sender weight) (declare (ignore sender)) (* 2 weight))))
POSTAGE

* (defmethod initialize-instance :after ((parcel parcel) &key)
    (check-type (parcel-weight parcel) (real 0)))
#<STANDARD-METHOD INITIALIZE-INSTANCE :AFTER (PARCEL) {12033016C3}>

* (parcel "Jake" -3)
;; Error (SIMPLE-TYPE-ERROR): The value of (PARCEL-WEIGHT PARCEL) is -3, which is not of type (OR (FLOAT 0.0) (RATIONAL 0)).

* (defparameter *parcel* (parcel "Jake" 3))
*PARCEL*

* (setf (slot-value *parcel* 'weight) "heavy")
"heavy"

* (defclass notice (mail) ()
    (:metaclass data-class)
    (:documentation "Something nobody asked for."))
#<DATA-CLASS NOTICE>

* (typep (make-instance 'notice) 'mail)
T

* (postage (make-instance 'notice))
;; Error (TYPE-ERROR): #<NOTICE {1203386783}> fell through ETYPECASE expression. Wanted one of (POSTCARD PARCEL).

* (load "quiddity.lisp")
T

* (defkind message
    "Something that arrives at Lazarus's house."
    (letter (sender string))
    (telegram (sender string) (cost (integer 0))))
MESSAGE

* (defclass eviction (message) ()
    (:metaclass kind-class))
;; Error (SIMPLE-ERROR): EVICTION can't be a kind of MESSAGE, which has only the variants LETTER, TELEGRAM.

* (defclass eviction (message) ()
    (:metaclass data-class))
;; Error (SIMPLE-ERROR): EVICTION can't be a kind of MESSAGE, which has only the variants LETTER, TELEGRAM.

* (defclass chain-letter (letter) ()
    (:metaclass kind-class))
;; Error (SIMPLE-ERROR): CHAIN-LETTER can't be a kind of LETTER, which has no variants.

* (list (find-class 'eviction nil) (find-class 'chain-letter nil))
(NIL NIL)

* (make-instance 'message)
;; Error (SIMPLE-ERROR): MESSAGE isn't a variant, but a type whose variants are LETTER, TELEGRAM.

* (defkind message
    "Something that arrives at Lazarus's house."
    (letter (sender string))
    (telegram (sender string) (cost (integer 0)))
    (eviction (issuer string)))
MESSAGE

* (eviction "the Manager")
(EVICTION "the Manager")

* (macroexpand-1 '(match message
                    ((letter from) from)
                    ((telegram from cost) (list from cost))))
;; Error (SIMPLE-ERROR): This match on MESSAGE doesn't handle EVICTION.
```

`postage` handles every variant of `mail`, and Variorum agreed that it did, but a notice is `mail` too, by `typep`, and `postage` has nothing to say about it.  You find out when one arrives.  The `:after` method caught a parcel of negative weight, and then let one through that weighs "heavy".

Quiddity refuses the eviction before there is any such class, so no instance of it can ever reach a `match`.  It makes no difference which of the two metaclasses the Golden Rule's managers ask for, and a variant can't be subclassed either, since a variant has no variants of its own.  There's still a way in, by the front door: define the type again, with `eviction` in its list.  Then every `match` that hasn't heard of evictions is refused the next time it's compiled, as the last form shows.

Other languages have this too, and call it *sealing*: `sealed` classes in Kotlin, Scala and Java, or any data type in Haskell, are closed to strangers because the people who designed the language decided that they could be.  Common Lisp's designers decided no such thing, and left you a protocol in which you can decide it for yourself, for one family of classes, without changing the language for anyone else.  Nothing here protects a type from somebody who is determined to get around it, who can always write another metaclass with its own `validate-superclass`, but they would have to do it on purpose.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-15-data-types/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-17-corps/">Next &raquo;</a><li>
</ul>
