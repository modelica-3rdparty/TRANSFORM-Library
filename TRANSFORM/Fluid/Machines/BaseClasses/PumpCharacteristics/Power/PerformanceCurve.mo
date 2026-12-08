within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power;
model PerformanceCurve   "Cubic spline of a characteristic curve of power vs. volume flow rate"
  extends PartialPowerChar;

  parameter SI.VolumeFlowRate V_flow_curve[:]={0,V_flow_nominal,1.5*
      V_flow_nominal} "Volume flow rate operating points (single pump)";
  parameter SI.Power W_curve[size(V_flow_curve, 1)]={0,W_nominal,2*W_nominal}
    "Pump head operating points";
  final parameter Real d_curve[size(V_flow_curve, 1)]=
      TRANSFORM.Math.splineDerivatives(
      x=V_flow_curve,
      y=W_curve,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=W_curve, strict=false))
    "Spline tangents at the support points (precomputed once for analytic derivative)";
  parameter Boolean useHomotopy=false
    "= true: initialization may start from a power linear in flow (homotopy)"
    annotation (Evaluate=true);
protected
  final parameter SI.VolumeFlowRate V_flow_start_h=max(abs(V_flow_start), 1e-5)
    "Start flow of the homotopy start-up form, not 0 (as in Pump)";

equation
  // The curve function is called with a relative speed of 1: affinityLaw_flow already scales
  // for speed, and the function would divide by it again.
  W = if useHomotopy then homotopy(affinityLaw_power*Math.PerformanceCurve(
    V_flow/affinityLaw_flow,
    V_flow_curve,
    W_curve,
    d_curve,
    1), N/N_nominal*V_flow/V_flow_start_h*Math.PerformanceCurve(
    V_flow_start_h,
    V_flow_curve,
    W_curve,
    d_curve,
    N/N_nominal)) else affinityLaw_power*Math.PerformanceCurve(
    V_flow/affinityLaw_flow,
    V_flow_curve,
    W_curve,
    d_curve,
    1);

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pump shaft power from a cubic spline through (<code>V_flow_curve</code>, <code>W_curve</code>),
scaled by the affinity laws: the curve is read at <code>V_flow/affinityLaw_flow</code> and multiplied by
<code>affinityLaw_power</code>, which includes the density ratio
<code>Medium.density(state)/d_nominal</code>.</p>
<p>With <code>useHomotopy = true</code> the power is written with <code>homotopy</code>: a tool that
initializes by homotopy starts from a power linear in flow,
<code>N/N_nominal*V_flow/V_flow_start*f(V_flow_start)</code>, with <code>V_flow_start</code> at least
1e-5 m3/s, as in <code>Pump</code>. The result after initialization is the same.</p>
</html>"));
end PerformanceCurve;
