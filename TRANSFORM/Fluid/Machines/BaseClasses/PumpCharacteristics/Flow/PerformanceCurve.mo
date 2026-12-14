within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow;
model PerformanceCurve
  "Spline | V_flow from head | User specified points"
  extends PartialFlowChar;
  parameter SI.Height head_curve[:]={0,head_nominal,2*head_nominal} "Head at each point, increasing";
  parameter SI.VolumeFlowRate V_flow_curve[size(head_curve, 1)]={1.5*V_flow_nominal,V_flow_nominal,0}
    "Volume flow rate at each point (single pump)";
  final parameter Real d_curve[size(head_curve, 1)]=
      TRANSFORM.Math.splineDerivatives(
      x=head_curve,
      y=V_flow_curve,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=V_flow_curve, strict=false))
    "Spline slope at each point";

  Real s(start=V_flow_start/unit_V_flow)
    "Curvilinear abscissa for the flow curve";

protected
  constant SI.Height unit_head=1;
  constant SI.VolumeFlowRate unit_V_flow=1;

equation
  // The curve function is called with a relative speed of 1: affinityLaw_head and
  // affinityLaw_flow already scale for speed, and the function would divide by it again.
  if checkValve then
    V_flow = homotopy(if s > 0 then s else 0, s);
  else
    s = 0;
  end if;
  if checkValve then
    V_flow =if s > 0 then affinityLaw_flow*TRANSFORM.Math.PerformanceCurve(
      head/affinityLaw_head,
      head_curve,
      V_flow_curve,
      d_curve,
      1) else 0;
  else
    V_flow =affinityLaw_flow*TRANSFORM.Math.PerformanceCurve(
      head/affinityLaw_head,
      head_curve,
      V_flow_curve,
      d_curve,
      1);
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Volume flow rate from a cubic spline through the points of <code>head_curve</code> and <code>V_flow_curve</code>, scaled by the affinity laws. Each head must have one flow, so a curve whose head first rises with flow cannot be used; for such a curve use <code>Pump</code> or <code>Pump_FourQuadrant</code>. Outside the points it continues as a straight line, so a head above the shut-off head gives reverse flow.</p>
</html>"));
end PerformanceCurve;
