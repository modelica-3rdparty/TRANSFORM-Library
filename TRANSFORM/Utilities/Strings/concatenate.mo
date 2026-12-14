within TRANSFORM.Utilities.Strings;
function concatenate "Joins strings into one"
  input String strings[:] "Strings to join";
  input String delimeter="" "Text between two strings";
  input Integer delimeterBound=0
    "Delimiter around the result: 0 none, 1 left, 2 right, 3 both";
  output String result "Joined string";
algorithm
  result := strings[1];
  for i in 2:size(strings, 1) loop
    result := result + delimeter + strings[i];
  end for;
  if delimeterBound == 1 or delimeterBound == 3 then
    result := delimeter + result;
  end if;
  if delimeterBound == 2 or delimeterBound == 3 then
    result := result + delimeter;
  end if;
  annotation (Documentation(info="<html>
<p>Joins strings into one, with <code>delimeter</code> between them.</p>
</html>"));
end concatenate;
