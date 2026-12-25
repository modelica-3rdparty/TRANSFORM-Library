within TRANSFORM.Media;
package Solids "Thermophysical properties of common alloys"
  extends Modelica.Icons.VariantsPackage;
  annotation (Documentation(info="<html>
<p>Properties of solids for walls, fuel and insulation: density, heat capacity, conductivity and specific enthalpy as functions of temperature. Models take one of these packages as their <code>Material</code>.</p>
<ul>
<li>The range from <code>T_min</code> to <code>T_max</code> is checked by the models of walls, which stop outside it. In several packages it is wider than the range of the data. See the page of the material.</li>
<li>The specific enthalpy is that of the solid, zero at <code>T_reference</code> unless the page says otherwise. Heat of melting is not included.</li>
<li>Many packages keep the default molar mass of 0.1 kg/mol, which is only a placeholder.</li>
<li><a href=\"modelica://TRANSFORM.Media.Solids.CustomSolids\">CustomSolids</a> holds materials with constant values given in their name. For another material, extend a package of <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids\">Solids</a>.</li>
</ul>
</html>"));
end Solids;
