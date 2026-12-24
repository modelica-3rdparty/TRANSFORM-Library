within TRANSFORM.PeriodicTable.Elements;
record Pu "Plutonium"
  extends TRANSFORM.PeriodicTable.Elements.PartialElement(symbol="Pu");
  annotation (Documentation(info="<html>
<p>Plutonium, <code>Pu</code>, atomic number 94: name, number of isotopes found in nature and molar mass from <a href=\"modelica://TRANSFORM.PeriodicTable.SimpleTable\">SimpleTable</a>.</p>
<p>The table has no molar mass for this element, which has no standard atomic weight: <code>MM</code> is the placeholder 999 kg/mol. Use the mass of the isotope instead.</p>
</html>"));
end Pu;
