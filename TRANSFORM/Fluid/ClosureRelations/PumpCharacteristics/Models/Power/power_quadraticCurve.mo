within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power;
function power_quadraticCurve
  "Quadratic power characteristic curve, including linear extrapolation"
  extends Icons.Function;
  import getCoeffs = TRANSFORM.Math.quadraticCoefficients;
  input SI.VolumeFlowRate V_flow "Volumetric flow rate";
  input SI.VolumeFlowRate[3] V_flow_curve "Volume flow rate for three operating points (single pump)";
  input SI.Power[3] W_curve "Power consumption for three operating points";
  output SI.Power W "Pump power consumption";
  output Real[3] cs "Curve coefficients";
protected
  Real[3] c = getCoeffs(V_flow_curve,W_curve) "Coefficients of quadratic power consumption curve";
algorithm
 assert(max(c[2].+2*c[3].*V_flow_curve) >= -Modelica.Constants.small,
        "Wrong pump curve -- W_curve must be monotonically increasing with increasing V_flow_curve",
        level=AssertionLevel.warning);
   // Quadratic through the three points; outside them, its tangent at the end V_flow leaves
   W := TRANSFORM.Math.quadraticCurve(V_flow, V_flow_curve, W_curve);
   W := max(0.0, W);
   cs := c;
  annotation(Documentation(revisions="<html>
</html>"));
end power_quadraticCurve;
