within TRANSFORM.Units.Conversions;
package Functions
  extends TRANSFORM.Icons.FunctionPackage;
  annotation (Documentation(info="<html>
<p>One package for each quantity; its name ends with the SI unit (<code>PrefixMultipliers</code> holds the prefixes instead). <code>from_X</code> converts from the unit X to the SI unit and <code>to_X</code> from the SI unit to X: <code>Distance_m.from_ft(3)</code> is 3 ft in meters. Two functions convert between pounds per square inch and meters of water directly. An underscore in the name of a unit means per: <code>btu_hrft2degF</code> is Btu/(h.ft2.degF).</p>
<p>Inputs and outputs have no unit, so the unit check of a tool does not find a wrong choice.</p>
</html>"));
end Functions;
