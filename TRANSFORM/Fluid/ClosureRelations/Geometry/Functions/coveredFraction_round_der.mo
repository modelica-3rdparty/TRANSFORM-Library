within TRANSFORM.Fluid.ClosureRelations.Geometry.Functions;
function coveredFraction_round_der "Derivative of coveredFraction_round with respect to time"
  extends TRANSFORM.Icons.Function;
  input SI.Length dlevel "Liquid level above the lower edge of the opening";
  input SI.Diameter diameter "Diameter of the opening";
  input SI.Velocity der_dlevel "Time derivative of the level";
  output Real der_fraction(unit="1/s") "Time derivative of the share below the level";
protected
  Real z=max(-1, min(1, 2*dlevel/diameter - 1)) "Level from the center of the opening, over its radius";
algorithm
  der_fraction := 4/(Modelica.Constants.pi*diameter)*sqrt(max(0, 1 - z^2))*der_dlevel;
  annotation (Documentation(info="<html>
<p>Width of the opening at the level, over its area, times the velocity of the level. It is zero with the level at an edge of the opening or beyond it.</p>
</html>"));
end coveredFraction_round_der;
