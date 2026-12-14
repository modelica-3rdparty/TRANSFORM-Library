within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power;
model PerformanceCurve   "Spline | Power from V_flow | User specified points"
  extends PartialPowerChar;

  parameter SI.VolumeFlowRate V_flow_curve[:]={0,V_flow_nominal,1.5*
      V_flow_nominal} "Volume flow rate at each point (single pump)";
  parameter SI.Power W_curve[size(V_flow_curve, 1)]={0,W_nominal,2*W_nominal}
    "Shaft power at each point (single pump)";
  final parameter Real d_curve[size(V_flow_curve, 1)]=
      TRANSFORM.Math.splineDerivatives(
      x=V_flow_curve,
      y=W_curve,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=W_curve, strict=false))
    "Spline slope at each point";
  parameter Boolean useHomotopy=false
    "= true to start the initialization from a power linear in flow"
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
<p>Shaft power from a cubic spline through the points of <code>V_flow_curve</code> and <code>W_curve</code>, scaled by the affinity laws for speed, diameter and density. Give <code>W_curve</code> for a fluid of density <code>d_nominal</code>.</p>
</html>"));
end PerformanceCurve;
