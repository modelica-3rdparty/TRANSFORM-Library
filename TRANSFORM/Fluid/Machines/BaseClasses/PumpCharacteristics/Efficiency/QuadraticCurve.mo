within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency;
model QuadraticCurve
  "Quadratic | Three points | End values held outside the data"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.PartialEfficiencyChar;

  parameter SI.VolumeFlowRate[3] V_flow_curve={0,V_flow_nominal,1.5*
      V_flow_nominal}
    "Volume flow rate for three operating points (single pump)";
  parameter Real[3] eta_curve(each unit="1")={0.0,1.0,0.75}
    "Efficiency at the three flow points V_flow_curve; by default highest at V_flow_nominal";

protected
  final parameter SI.Efficiency eta_max=TRANSFORM.Math.quadraticCurveMaximum(V_flow_curve, eta_curve)
    "Highest efficiency of the curve between its first and last flow";

equation
  assert(eta_max <= 1 + 1e-6, "The quadratic through eta_curve reaches an efficiency of " + String(eta_max)
    + ", above 1, between its points. Check V_flow_curve and eta_curve.", AssertionLevel.warning);

  // Outside the data the flow is held at the nearest end, so eta holds its end value
  eta = max(0.0,min(1.0,affinityLaw_efficiency*TRANSFORM.Math.quadraticCurve(
    noEvent(min(max(V_flow/affinityLaw_flow, min(V_flow_curve)), max(V_flow_curve))),
    V_flow_curve,
    eta_curve)));

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Efficiency from the quadratic through the three points (<code>V_flow_curve</code>,
<code>eta_curve</code>), read at the flow scaled by the affinity laws and kept between 0 and 1;
outside the flows of <code>V_flow_curve</code> it holds the value at the nearest end.</p>
</html>"));
end QuadraticCurve;
