Nonterminals fdf fields field value name.
Terminals '<<' '>>' '[' ']' 'FDF' 'V' 'T' 'Kids' Fields endobj trailer Root '%%EOF' string Yes No Off unset '(' ')'.
Rootsymbol fdf.

fdf -> '<<' 'FDF' '<<' Fields '[' fields ']' '>>' '>>' endobj trailer '<<' Root '>>' '%%EOF' : '$6'.
field -> '<<' value name '>>' : {'$3', '$2'}.
field -> '<<' 'Kids' '[' fields ']' name '>>' : {'$6', '$4'}.
fields -> field : ['$1']. % single field list (and base case for recursion)
fields -> field fields : ['$1' | '$2'].

value -> 'V'  string : list_to_binary(extract_token('$2')).
value -> 'V' Yes : true.
value -> 'V' No : false.
value -> 'V' Off : false.
value -> 'V' unset : nil.

name -> 'T' string : list_to_binary(extract_token('$2')).

Erlang code.
extract_token({_Token, _Line, Value}) -> Value.
