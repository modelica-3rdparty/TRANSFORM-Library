within TRANSFORM.Utilities.Strings;
function fillNumString
  "Array of copies of a string, with numbers if wanted"
  extends Modelica.Icons.Function;
  input Integer n(min=0) = 1 "# of copies";
  input String string=" " "String to copy";
  input Integer iStart=1 "First number with number = true";
  input Boolean number=true
    "= true to add _1, _2, ... to the copies";
  output String[n] arrayString "Copies of the string";
protected
  Integer iNum=iStart;
algorithm
  if number then
    for i in 1:n loop
      arrayString[i] := Modelica.Utilities.Strings.replace(
          string + "_" + Modelica.Math.Vectors.toString({iNum}),
          " ",
          "");
      iNum := iNum + 1;
    end for;
  else
    arrayString := fill(string, n);
  end if;
  annotation (Documentation(info="<html>
<p>Copies a string <code>n</code> times and can add a running number to each copy, for example to name groups of precursors. With <code>number = true</code> all spaces in the string are removed.</p>
</html>"));
end fillNumString;
