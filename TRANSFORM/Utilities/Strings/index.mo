within TRANSFORM.Utilities.Strings;
function index "Position of a string in a list"
  input String key "String to look for";
  input String[:] keys "List of strings";
  output Integer i "Position of key in keys, 0 if it is not there";
algorithm
  i := Modelica.Math.BooleanVectors.firstTrueIndex({k == key for k in keys});
  annotation (Documentation(info="<html>
<p>Position of <code>key</code> in the list <code>keys</code>: the first one if it occurs more than once, 0 if it does not occur.</p>
</html>"));
end index;
