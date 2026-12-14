within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power;
model PerformanceCurve   "Spline | Power from V_flow | User specified points"
  extends PartialPowerChar;
  parameter SI.VolumeFlowRate V_flow_curve[:]={0,V_flow_nominal,1.5*
      V_flow_nominal}
    "Volume flow rate at each point (single pump)";
  parameter SI.Power W_curve[size(V_flow_curve, 1)]={0,W_nominal,2*W_nominal}
    "Shaft power at each point (single pump)";
  final parameter Real d_curve[size(V_flow_curve, 1)]=
      TRANSFORM.Math.splineDerivatives(
      x=V_flow_curve,
      y=W_curve,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=W_curve, strict=false))
    "Spline slope at each point";
  parameter Boolean useDensityScaling=false
    "= true to scale the power with the density over d_nominal"
    annotation (Evaluate=true);
equation
  W = homotopy((if useDensityScaling then Medium.density(state)/d_nominal else 1)*affinityLaw*
    TRANSFORM.Math.PerformanceCurve(
          V_flow/(diameter/diameter_nominal)^n_D,
          V_flow_curve,
          W_curve,
          d_curve,
          N/N_nominal), N/N_nominal*V_flow/(V_flow_start)*
    TRANSFORM.Math.PerformanceCurve(
          V_flow_start,
          V_flow_curve,
          W_curve,
          d_curve,
          N/N_nominal));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Shaft power from a cubic spline through the points of <code>V_flow_curve</code> and <code>W_curve</code>, scaled by the affinity laws for speed and diameter. It follows the density of the fluid only with <code>useDensityScaling = true</code>; set this when the fluid is not at <code>d_nominal</code>.</p>
</html>"));
end PerformanceCurve;
