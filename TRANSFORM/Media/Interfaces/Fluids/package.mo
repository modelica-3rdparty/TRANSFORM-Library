within TRANSFORM.Media.Interfaces;
package Fluids
  annotation (Documentation(info="<html>
<p>Base classes for liquids. For a new liquid, <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a> (density linear in temperature and pressure, constant heat capacity) is the simplest start; <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other\">PartialSimpleMedium_other</a> makes every property linear in temperature and <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased\">TableBased</a> fits polynomials to tables.</p>
</html>"));
end Fluids;
