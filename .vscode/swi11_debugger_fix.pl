/*  swi11_debugger_fix.pl -- make New-VSC-Prolog's debugger pause under SWI-Prolog 11.

    The extension's debugger.pl ends its breakpoint check with the catch-all
    clause  check_breakpoint(_).  which leaves the trace action unbound.
    Older SWI-Prolog versions treated an unbound action as "hand over to the
    interactive tracer", which then read Step/Continue commands from VS Code.
    SWI-Prolog 11 instead prints "Unknown trace action" and keeps running,
    so the debugger never stops.

    This file is preloaded by .vscode/launch.json (runtimeArgs: -s).  While
    debugger.pl is being loaded, it drops that one clause.  The trace hook
    then *fails* when there is nothing to skip, and a failing
    prolog_trace_interception/4 is documented to fall back to the normal
    tracer -- the old behaviour.  The installed extension is not modified.
*/

:- multifile user:term_expansion/2.
:- dynamic user:term_expansion/2.

user:term_expansion(check_breakpoint(Action), []) :-
    var(Action),
    prolog_load_context(module, prolog_debugger).

% While stepping, the extension reports a call that no clause matches as
% "Unknown message: not_found(Goal)".  Say what it means instead.
:- multifile prolog:message//1.

prolog:message(not_found(Goal)) -->
    [ 'No clause matches ~p, so this call will fail'-[Goal] ].
