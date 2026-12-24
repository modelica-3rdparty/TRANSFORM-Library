within TRANSFORM.PeriodicTable.Elements;
partial record PartialElement "Base class for the records of elements"
  constant Integer Z=TRANSFORM.Utilities.Strings.index(symbol, TRANSFORM.PeriodicTable.SimpleTable.symbol)
    "Atomic Number";
  constant String symbol "Symbol";
  constant String name=TRANSFORM.PeriodicTable.SimpleTable.name[Z]
    "Element name";
  constant Integer isotopesNatural=TRANSFORM.PeriodicTable.SimpleTable.isotopesNatural[
      Z] "Naturally occuring isotopes";
  constant SI.MolarMass MM=TRANSFORM.PeriodicTable.SimpleTable.MM[Z]
    "Molar Mass";
  annotation (Documentation(info="<html>
<p>Base class for the elements. From the <code>symbol</code> it finds the atomic number <code>Z</code> and reads the name, the number of isotopes found in nature and the molar mass <code>MM</code> from <a href=\"modelica://TRANSFORM.PeriodicTable.SimpleTable\">SimpleTable</a>.</p>
</html>"));
end PartialElement;
