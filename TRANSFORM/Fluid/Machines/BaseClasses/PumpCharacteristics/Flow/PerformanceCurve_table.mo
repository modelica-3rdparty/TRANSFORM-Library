within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow;
model PerformanceCurve_table
  "Spline | V_flow from head | Points in one table"
  extends PartialFlowChar;
  parameter Real table[:,2] = [0,1.5*V_flow_nominal; head_nominal,V_flow_nominal;
        2*head_nominal,0] "Head [m] in column 1, volume flow rate [m3/s] in column 2";
  final parameter SI.Length head_curve[size(table, 1)]=table[:,1] "Head at each point, increasing";
  final parameter SI.VolumeFlowRate V_flow_curve[size(table, 1)]=table[:,2]
    "Volume flow rate at each point (single pump)";
  final parameter Real d_curve[size(table, 1)]=
      TRANSFORM.Math.splineDerivatives(
      x=head_curve,
      y=V_flow_curve,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=V_flow_curve, strict=false))
    "Spline slope at each point";

  Real s(start=V_flow_start/unit_V_flow)
    "Flow the curve gives, negative or zero above the shut-off head (checkValve = true only)";

protected
  constant SI.Height unit_head=1;
  constant SI.VolumeFlowRate unit_V_flow=1;

equation
  // The curve function is called with a relative speed of 1: affinityLaw_head and
  // affinityLaw_flow already scale for speed, and the function would divide by it again.
  // With the check valve, s is the curve's flow also when it is negative (head above the
  // shut-off head), so it is defined while the valve is closed and the valve opens again.
  // abs(): a shaft turning backwards must not turn a head above the shut-off head into forward flow.
  if checkValve then
    V_flow = homotopy(if s > 0 then s*unit_V_flow else 0, s*unit_V_flow);
    s*unit_V_flow = abs(affinityLaw_flow)*TRANSFORM.Math.PerformanceCurve(
      head/affinityLaw_head,
      head_curve,
      V_flow_curve,
      d_curve,
      1);
  else
    s = 0;
    V_flow = affinityLaw_flow*TRANSFORM.Math.PerformanceCurve(
      head/affinityLaw_head,
      head_curve,
      V_flow_curve,
      d_curve,
      1);
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The curve of <code>PerformanceCurve</code>, with the points in one table; the same limits hold.</p>
</html>"));
end PerformanceCurve_table;
