<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-04-00-gui/">Cross-Platform Desktop Applications</a></li>
  <li class="active">One Codebase, Every Desktop</li>
</ol>

## Case Study 3.4.1

# One Codebase, Every Desktop

<!-- Sources checked on 2026-12-31: the system definitions and licence files of LTK, McCLIM, CLOG, cl-gtk4 and Deploy in the 2026-12-26 Quicklisp dist, and their repositories for their latest commits (McCLIM's GitHub repository, which now points to Codeberg; Codeberg itself couldn't be reached from the workspace); the dist's releases.txt, for what isn't in it; IUP's own site (tecgraf.puc-rio.br/iup) and its Wikipedia entry, for its drivers, licence and latest release; libui-ng's repository and README, for its status, licence and latest commit; and the LispWorks 8.1 CAPI User Guide, Section 19.5, for the host libraries CAPI uses. -->

A desktop application that's meant for people who aren't programmers has to live up to three platforms at once.  Windows, macOS and Linux each have their own conventions: where the menus are, what the keyboard shortcuts are, which way the buttons in a dialog are ordered, what an open-file dialog looks like, which font is used for a label, and where an application keeps the files that it saves for its user.  Users notice when an application ignores them, even when they can't say what's wrong; it feels foreign, and a little untrustworthy.  So "cross-platform" means more than compiling for each platform: it means fitting into each one, without writing the application three times.

There are three ways to go about it, and every toolkit takes one of them.  The first is to draw every widget yourself, on every platform, as GTK does, and as Qt and Flutter do, with styles that imitate each platform's look to a greater or lesser degree.  The application looks the same everywhere, which is a strength for a program like a professional design tool, and a weakness everywhere else, since it never quite looks like its neighbours.  The second is to make the window a web page, as Electron and Tauri do, with a browser engine inside the application or borrowed from the system: the interface can use everything the web can do, at the cost of a large download, or of a browser that's different on every platform, and of a look that belongs to no platform at all.  The third is to wrap each platform's own widgets behind one interface, as wxWidgets does for C++ and SWT does for Java, so that a button on Windows is a Windows button, drawn by Windows, and a button on a Mac is an AppKit button; the application looks and works like its neighbours, because it's made of the same parts, at the cost of being limited to the widgets that every platform has.

The third way has two small, well-known representatives in C, each of them labelled here as open source:

* **IUP**, the Portable User Interface, from Tecgraf at the Pontifical Catholic University of Rio de Janeiro, has been developed since the 1990s, and is MIT-licensed; its latest release is 3.32, from January 2025.  Its interface is very small, a few functions and a set of named attributes for every kind of element, and it can be scripted from Lua.  It uses Win32 on Windows, GTK on Linux and the BSDs, and Motif on older Unix systems, but it has no driver of its own for Cocoa, so on a Mac it isn't native.
* **libui**, by Pietro Gagliardi, and its fork **libui-ng**, "libui for the next generation", are smaller still, MIT-licensed, and bound from many languages.  libui-ng uses Win32, Cocoa and GTK 3, so it's native on all three platforms, but it describes itself as mid-alpha software, its last commit was in March 2025, and it offers a narrow set of controls, with a drawing interface of its own.

Both show what the third way is good at, and both share its limits.  Each offers the controls that every one of its platforms has, and no more, so an application that needs a control that only one platform has is out of luck.  Each needs a C compiler and a build for every platform before a program can use it, and then a binding for every language.  And each one's design lives in C: a binding can only follow it, so a Lisp program that uses IUP or libui is written in terms of C's handles and callbacks, not Lisp's objects, and a Lisp programmer who wants a new kind of pane has to write it in C.  Neither has a binding in the current Quicklisp dist.

LispWorks' **CAPI** (commercial) takes the third way too, and shows what it looks like when the design lives in Lisp instead.  Every element of an interface, from a window to a menu item, is a CLOS object, with an interface class defined in Lisp, by `capi:define-interface`; its panes, layouts and menus are made from those objects' slots; and the platform's own widgets are a backend behind them, the *host library*, which is Win32 on Windows, Cocoa on macOS and GTK on Linux, FreeBSD and Solaris.  Drawing, in an output pane, goes through Graphics Ports, which is the same on every platform.  So a CAPI program is ordinary Lisp, it runs unchanged on every platform that LispWorks supports, and it looks like a Windows program on Windows and a Mac program on a Mac.

Quicklisp's own toolkits each take one of the other two ways, and each is worth knowing:

* **LTK** (open source), by Peter Herth, drives Tcl/Tk from Lisp, through a `wish` process that it talks to over a pipe.  It's the simplest way to put a window on any platform that Tk runs on, but it looks like Tk, and its last commit was in 2022.
* **McCLIM** (open source) is the Common Lisp Interface Manager, written in Lisp, with ideas of its own about interfaces, such as *presentations*, output that remembers the object it stands for; you'll build something like them in Chapter 3.27.  It draws through X11, so on Windows and macOS it needs an X server, and its development has moved from GitHub to Codeberg.
* **CLOG** (open source), by David Botton, drives a web page from Lisp, over a WebSocket of the kind that the notice board in Chapter 3.1 used for its live updates, and can run it in a browser window of its own.  It's actively maintained, and it takes the web's way.
* **cl-gtk4** (open source), by Bohong Huang, binds GTK4 through GObject introspection.  It's GTK's way, and on Windows and macOS the application has to ship GTK too.

Each of these is a good tool for what it does, but none of them is built like CAPI, and the reason matters more than the toolkits themselves.  CAPI's design keeps three things apart: what an interface is, which is Lisp objects; how it's shown, which is a protocol that a backend implements; and what each platform does, which is the backend's own business.  An open-source library built the same way gets everything that makes CAPI pleasant, an interface that's written in Lisp and extended in Lisp, without a C library to build for every platform, since each backend is Lisp code that calls the platform through CFFI.  A new platform is a new backend, a new kind of pane is a new class and a few methods, and a test can run the whole interface on a backend that draws nothing at all.

I think the backend protocol is where the expertise in a library like this really lies, much more than in any one backend.  Every platform disagrees with the others about who owns a widget, which thread may touch it, when it's drawn, which way is up, and whether a dialog waits for its answer or calls you back later, and each of those disagreements has to be settled once, in the protocol, so that it never reaches the application.  In my experience, it also pays to start with fewer kinds of control, each done properly on every platform, than with many done well on one, which is the trap that most cross-platform toolkits fall into.  In the Project, you'll build such a library, with a backend for each of the three platforms, and test it on one small application from start to finish.

<ul class="pager">
  <li class="previous"><a href="/book/3-04-00-gui/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-04-02-native-interface-layer/">Next &raquo;</a><li>
</ul>
