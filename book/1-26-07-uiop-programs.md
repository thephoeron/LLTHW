<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">UIOP: Running Other Programs</li>
</ol>

## Exercise 1.26.7

# UIOP: Running Other Programs

A lot of useful programs are already installed on your computer, and there's no need to rewrite them in Lisp in order to use them from a program of your own.  With `uiop:run-program`, you can start another program from Lisp, pass it whatever arguments and input it needs, and get back everything it printed once it finishes.

In this exercise, we will be using `echo`, `sort`, and `ls`, which come with macOS and practically every Linux distribution.  On Windows, `run-program` uses the Command Prompt in place of a POSIX shell, so you can only follow along from a Lisp installed in the Windows Subsystem for Linux.

### In the REPL

```lisp
(uiop:run-program '("echo" "Sealed, 1939") :output :string)

(uiop:run-program '("echo" "Sealed, 1939") :output '(:string :stripped t))

(with-input-from-string (names (format nil "Rogers~%Baird~%Pinero~%"))
  (uiop:run-program '("sort") :input names :output :lines))

(uiop:run-program '("ls" "no-such-envelope") :ignore-error-status t)

(uiop:run-program '("ls" "no-such-envelope"))

(defparameter *name* "Baird; echo And Bidwell, too")

(uiop:run-program (format nil "echo ~A" *name*) :output :lines)

(uiop:run-program (list "echo" *name*) :output :lines)

(uiop:run-program (format nil "echo ~A | sort" (uiop:escape-sh-token *name*))
                  :output :lines)

(uiop:getenv "HOME")

(uiop:getenv "NO_SUCH_VARIABLE")
```

### What You Should See

```lisp
* (uiop:run-program '("echo" "Sealed, 1939") :output :string)
"Sealed, 1939
"
NIL
0

* (uiop:run-program '("echo" "Sealed, 1939") :output '(:string :stripped t))
"Sealed, 1939"
NIL
0

* (with-input-from-string (names (format nil "Rogers~%Baird~%Pinero~%"))
    (uiop:run-program '("sort") :input names :output :lines))
("Baird" "Pinero" "Rogers")
NIL
0

* (uiop:run-program '("ls" "no-such-envelope") :ignore-error-status t)
NIL
NIL
2

* (uiop:run-program '("ls" "no-such-envelope"))
;; Error (ERROR): Subprocess #<UIOP/LAUNCH-PROGRAM::PROCESS-INFO {1201FAF4C3}> with command ("ls" "no-such-envelope") exited with error code 2

* (defparameter *name* "Baird; echo And Bidwell, too")
*NAME*

* (uiop:run-program (format nil "echo ~A" *name*) :output :lines)
("Baird" "And Bidwell, too")
NIL
0

* (uiop:run-program (list "echo" *name*) :output :lines)
("Baird; echo And Bidwell, too")
NIL
0

* (uiop:run-program (format nil "echo ~A | sort" (uiop:escape-sh-token *name*))
                    :output :lines)
("Baird; echo And Bidwell, too")
NIL
0

* (uiop:getenv "HOME")
"/home/you"

* (uiop:getenv "NO_SUCH_VARIABLE")
NIL
```

With the `:output` option, you can get the program's output back as a single string, as a string without the newline at the end, or as a list of lines; without it, the output is simply discarded.  The `:input` option works in the other direction---the string stream in the third example supplies the names that `sort` would read from the keyboard if you ran it at the command line.

You also get two more values back every time.  The second is the program's error output, which is `NIL` here because it has to be requested separately with `:error-output`, and the third is its *exit code*, a number that every program returns to the operating system when it finishes.  By convention, zero means that the program succeeded, and anything else means that it failed---when you ask `ls` for a file that doesn't exist, it returns `2` on Linux, and `1` on macOS.  A failure like this normally signals an error in Lisp as well, which you can prevent with `:ignore-error-status` in order to examine the exit code for yourself.

The examples with `*name*` show the difference between the two ways of specifying a command.  When you pass `run-program` a string, it is handed over to your system's *shell*, the same program that reads what you type at the command line.  A semicolon separates one command from the next in the shell, which is why you get two lines back, one from each `echo`---if `*name*` had been entered into a form by one of your users, you would have just run their command without knowing it.

When you pass `run-program` a list instead, you bypass the shell completely---the first item in the list is the program to run, and the rest are passed to it as arguments, exactly as they are.  Since `*name*` is now a single argument, you get the whole string back from `echo`, semicolon included, and can pass any other user input to a program the same way, without the shell ever running it as a command.  When you need the features of the shell itself, such as pipes or wildcards, you have to go back to using a string, and escape any user input in it with `uiop:escape-sh-token` first---it does the same job for the shell that `quote-meta-chars` does for regular expressions.

Finally, with `uiop:getenv`, you can look up an *environment variable*, one of the named settings that your operating system passes along to every program it starts.  The value always comes back as a string, or as `NIL` if there is no variable with that name.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-06-uiop-files/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-08-dates/">Next &raquo;</a><li>
</ul>
