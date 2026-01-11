Definitions.

WHITESPACE = [\n\s]
STRING_LITERAL = ([a-zA-z0-9\-\s<>\?]|\\\(|\\\))

Rules.

<<          : {token, {'<<', TokenLine}}.
>>          : {token, {'>>', TokenLine}}.
\[          : {token, {'[', TokenLine}}.
\]          : {token, {']', TokenLine}}.
/FDF        : {token, {'FDF', TokenLine}}.
/Fields         : {token, {'Fields', TokenLine}}.
/Kids         : {token, {'Kids', TokenLine}}.

% \(          : {token, {'(', TokenLine}}.
% \)          : {token, {')', TokenLine}}.
/V : {token, {'V', TokenLine}}.
/T : {token, {'T', TokenLine}}.
\({STRING_LITERAL}*\) : {token, {string, TokenLine, strip_brackets(TokenChars)}}.
/Off  : {token, {'Off', TokenLine}}.
/No  : {token, {'No', TokenLine}}.
/Yes  : {token, {'Yes', TokenLine}}.
/  : {token, {unset, TokenLine}}.

% /V\s\({STRING_LITERAL}*\) : {token, {'V', TokenLine, TokenChars}}.
% /V\s\/ : {token, {'V', TokenLine, TokenChars}}.
% /V\s\/Off : {token, {'V', TokenLine, TokenChars}}.
% /V\s\/No : {token, {'V', TokenLine, TokenChars}}.
% /V\s\/Yes : {token, {'V', TokenLine, TokenChars}}.
% /T\s\({STRING_LITERAL}*\) : {token, {'T', TokenLine, TokenChars}}.

endobj         : {token, {endobj, TokenLine}}.
trailer         : {token, {trailer, TokenLine}}.
/Root\s1\s0\sR : {token, {'Root', TokenLine, TokenChars}}.
\%\%EOF : {token, {'%%EOF', TokenLine}}.



{WHITESPACE}+  : skip_token.

Erlang code.

strip_brackets([$( | Rest]) -> lists:droplast(Rest).
