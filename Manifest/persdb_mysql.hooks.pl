:- module(_, [], [dcg, ciaobld(bundlehooks)]).

:- doc(title,  "Bundle Hooks for persdb_mysql").

% ---------------------------------------------------------------------------
% Configuration

:- use_module(ciaobld(detcheader), [detect_c_headers/1]).
:- use_module(library(messages), [warning_message/1]).
:- use_module(library(system), [find_executable/2]).
:- use_module(library(process), [process_call/3]).
:- use_module(library(lists), [append/3]).

% (hook)
can_enable(R) :-
    ( mysql_installed -> R = yes
    ; R = no("MySQL has not been detected (mysql/mysql.h); install its client development files first to use the MySQL interface")
    ).

mysql_installed :-
    detect_c_headers(['mysql/mysql.h']).

% Note: libmysqlclient-dev in Debian

% ---------------------------------------------------------------------------
% Build

:- use_module(ciaobld(messages_aux), [normal_message/2]).
:- use_module(library(llists), [flatten/2]).
:- use_module(library(bundle/bundle_paths), [bundle_path/3]).
:- use_module(ciaobld(third_party_config), [foreign_config_atmlist/4]).
:- use_module(ciaobld(third_party_install), [third_party_path/2]).
:- use_module(ciaobld(builder_aux), [add_rpath/3]).
:- use_module(ciaobld(builder_aux), [update_file_from_clauses/3]).

% Prepare source for build
% (e.g., for automatically generated code, foreign interfaces, etc.)
% (hook)
prepare_build_bin :-
    mysql_prepare_bindings.

mysql_auto_install(_) :- fail.
% (hook)
foreign_config_tool(mysql, 'mysql_config').

% (not called for a disabled bundle)
mysql_prepare_bindings :-
    normal_message("configuring MySQL interface", []),
    foreign_config_atmlist(persdb_mysql, mysql, 'cflags', CompilerOpts),
    foreign_config_atmlist(persdb_mysql, mysql, 'libs', LinkerOpts1),
    ( mysql_auto_install(yes) ->
        % If installed as a third party, ./third-party/lib
        LibDirs = [~third_party_path(libdir)]
    ; LibDirs = []
    ),
    add_rpath(executable_path, LinkerOpts1, LinkerOpts),
    T = [(:- extra_compiler_opts(CompilerOpts)),
         (:- use_foreign_library_dir(LibDirs)),
         (:- extra_linker_opts(LinkerOpts))],
    update_file_from_clauses(T, ~bundle_path(persdb_mysql, 'lib/persdb_mysql/linker_opts_auto.pl'), _).

