within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function invertTemp "Function to invert temperatures"
  extends Modelica.Icons.Function;
  input Real[:] table "Table temperature data";
  input Boolean Tink "= true if the table is in K, false if in degrees Celsius";
  output Real invTable[size(table,1)] "Inverted temperatures";
algorithm
  for i in 1:size(table,1) loop
    invTable[i] := if Tink then 1/table[i] else 1/
      Modelica.Units.Conversions.from_degC(table[i]);
  end for;
  annotation(smoothOrder=3,
    Documentation(info="<html>
<p>One divided by the absolute temperature, for each value of a table. <code>Tink</code> tells whether the table is in K (<code>true</code>) or in degrees Celsius (<code>false</code>).</p>
<p>The viscosity of a liquid is fitted as a function of this inverse. <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased\">TableBased</a> calculates it by itself; this function is for the user of a table.</p>
</html>"));
end invertTemp;
