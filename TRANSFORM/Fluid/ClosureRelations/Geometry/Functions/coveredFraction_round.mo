within TRANSFORM.Fluid.ClosureRelations.Geometry.Functions;
function coveredFraction_round "Share of an upright round opening that lies below a liquid level"
  extends TRANSFORM.Icons.Function;
  input SI.Length dlevel "Liquid level above the lower edge of the opening";
  input SI.Diameter diameter "Diameter of the opening";
  output SI.DimensionlessRatio fraction "Area below the level over the area of the opening";
protected
  Real z=max(-1, min(1, 2*dlevel/diameter - 1)) "Level from the center of the opening, over its radius";
algorithm
  fraction := 0.5 + (asin(z) + z*sqrt(max(0, 1 - z^2)))/Modelica.Constants.pi;
  annotation (derivative(zeroDerivative=diameter)=coveredFraction_round_der, Documentation(info="<html>
<p>Segment of a circle: 0 with the level at the lower edge or below it, 0.5 at the center, 1 at the upper edge or above it.</p>
</html>"));
end coveredFraction_round;
