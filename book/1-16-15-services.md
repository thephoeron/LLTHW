<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Running Your Daemon as a Service</li>
</ol>

## Exercise 1.16.15

# Running Your Daemon as a Service

The daemon still stops when you close its terminal, and it doesn't start again when your computer does.  Those are the service manager's jobs.  Every operating system has one, and each describes its services in its own way.  On most Linux systems, it's *systemd*, and a service is described by a *unit file*: a short text file that says what to run, as which user, with which environment, and what to do when it stops.

systemd stops a service by sending it the `TERM` signal, which asks a program to end.  SBCL ends the program when it receives `TERM`, with exit code `0`, so your daemon needs no code of its own for that; other implementations may handle it differently.  Everything the daemon writes to standard error goes into systemd's log, the *journal*, so the access log from the last exercise is kept for you.

This exercise needs a Linux system with systemd, and an account that can use `sudo`.

### In the File

In your `cli` folder, create `howard-records.service`, replacing `you` with your user name, and the path with the full path of your `cli` folder:

```
[Unit]
Description=Records of the Howard Families
After=network.target

[Service]
ExecStart=/home/you/cli/howard-records
Environment=HOWARD_RECORDS_PORT=8080
User=you
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

### On the Command Line

```
$ systemd-analyze verify howard-records.service
$ sudo cp howard-records.service /etc/systemd/system/
$ sudo systemctl daemon-reload
$ sudo systemctl enable --now howard-records
$ systemctl status howard-records
$ curl http://localhost:8080/static/founding.txt
$ journalctl -u howard-records
$ sudo systemctl stop howard-records
$ sudo systemctl disable howard-records
```

### What You Should See

```
$ systemd-analyze verify howard-records.service
$ curl http://localhost:8080/static/founding.txt
The Howard Foundation was established in 1875 by the will of Ira Howard.
```

<!-- To be verified by the author (2026-12-11): Claude's workspace doesn't run systemd, so only systemd-analyze verify and the daemon itself were run there.  The systemctl and journalctl commands and the behaviour described below have not been tested. -->

`systemd-analyze verify` checks a unit file without installing it, and prints nothing when it finds no problems; if the program in `ExecStart` doesn't exist, or the user is unknown, it says so.  `[Unit]` describes the service, and `After=network.target` starts it once the network is up.  `[Service]` says how to run it: `ExecStart` takes the full path of the program and its arguments, `Environment` sets the port through the environment variable you gave the daemon in the last exercise, `User` runs it as you rather than as the all-powerful `root`, and `Restart=on-failure` starts it again if it ever exits with an error.  `[Install]` says when it should start at boot: `multi-user.target` is the point in start-up where a normal system is ready for its users.

`daemon-reload` tells systemd to read its unit files again, and `enable --now` starts the service now and every time the computer starts.  `systemctl status` shows whether it's running, its process number, and the last few lines it wrote; `journalctl -u` shows everything it has written, access log included, with systemd's own timestamps in front.  `stop` sends the `TERM` signal, and `disable` stops it from starting at boot.

Other systems do the same job differently.  On macOS, *launchd* runs a service described by a property list file in `/Library/LaunchDaemons`, loaded with `launchctl`.  On Windows, a service has to answer the *Service Control Manager*'s requests, which an ordinary console program doesn't, so it's usually run through a small wrapper program that does it for you; LispWorks' Delivery comes with an example of a Windows service written in Lisp itself.  Whichever you use, the daemon's three jobs don't change.

### Your Own Web App

Write a unit file for your own web app, check it with `systemd-analyze verify`, and install it.  Restart your computer, and check that your site came back by itself.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-14-daemon/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-16-clon/">Next &raquo;</a><li>
</ul>
