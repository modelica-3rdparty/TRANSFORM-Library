within TRANSFORM.Media.Interfaces;
package Solids
  annotation (Documentation(info="<html>
<p>Base classes for solids. <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy\">PartialSimpleAlloy</a> takes formulas, <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy_TableBased\">PartialSimpleAlloy_TableBased</a> fits polynomials to tables and <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy_SplineBased\">PartialSimpleAlloy_SplineBased</a> joins the points of tables with splines.</p>
<p>With formulas, the specific enthalpy must be the integral of the heat capacity: models of walls store energy with the enthalpy, not with the heat capacity.</p>
</html>"));
end Solids;
