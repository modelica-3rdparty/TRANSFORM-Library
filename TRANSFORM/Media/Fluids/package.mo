within TRANSFORM.Media;
package Fluids "Liquids: molten salts, liquid metals, oils, glycol and water"
  extends Modelica.Icons.VariantsPackage;
  annotation (Documentation(info="<html>
<p>Liquids for heat transfer and as nuclear coolant: molten salts, liquid metals, oils, glycol and simplified water. Most come in two parts: a package named <code>Utilities</code>, with the functions of temperature and their sources, and a medium that uses them.</p>
<ul>
<li><code>Linear...</code>: density linear in temperature and pressure, constant heat capacity. Fast, and accurate near the reference temperature.</li>
<li><code>ConstantProperty...</code>: all properties constant.</li>
<li><code>TableBased...</code>: polynomials fitted to tables.</li>
</ul>
<p>None of them boils or freezes: the range has to be watched by the user.</p>
</html>"));
end Fluids;
