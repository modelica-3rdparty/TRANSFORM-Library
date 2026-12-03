within TRANSFORM.Obsolete.Fluid.ClosureRelations.PumpCharacteristics.Models.Head;
model PerformanceCurvenew
  "Cubic spline of a characteristic curve of head vs. volume flow rate"
  extends TRANSFORM.Obsolete.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PartialFlowChar2;
  parameter SI.Height head_curve[:]={2*head_nominal,
      head_nominal,0} "Pump head nominal operating points";
  parameter SI.VolumeFlowRate V_flow_curve[size(head_curve, 1)]={0,V_flow_nominal,1.5*
      V_flow_nominal}
    "Volume flow rate nominal operating points (single pump)";
  final parameter Real d_curve[size(head_curve, 1)]=
      TRANSFORM.Math.splineDerivatives(
      x=head_curve,
      y=V_flow_curve,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=V_flow_curve, strict=false))
    "Spline tangents at the support points (precomputed once for analytic derivative)";

  Real s(start=head_start/unit_head)
    "Curvilinear abscissa for the flow curve in parametric form (either volume flow rate or head)";
//   final parameter SI.Height head_start=
//       Functions.PerformanceCurve(
//       V_flow_start,
//       V_flow_curve,
//       head_curve,
//       N_nominal/N_nominal) "Used for simplified initialization model";
protected
  constant SI.Height unit_head=1;
  constant SI.VolumeFlowRate unit_V_flow=1;

equation
  // The curve function is called with a relative speed of 1: affinityLaw_head and
  // affinityLaw_flow already scale for speed, and the function would divide by it again.
  if checkValve then
    head = homotopy(if s > 0 then s else 0, s);
    //V_flow = homotopy(TRANSFORM.Math.spliceTanh(V_flow,0,s,0.001),s);
  else
    s = 0;
  end if;
  if checkValve then
    V_flow = if s > 0 then affinityLaw_flow*
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Functions.PerformanceCurve(
            head/affinityLaw_head,
            head_curve,
            V_flow_curve,
            d_curve,
            1) else 0;
  else
    V_flow = affinityLaw_flow*
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Functions.PerformanceCurve(
            head/affinityLaw_head,
            head_curve,
            V_flow_curve,
            d_curve,
            1);
  end if;
  annotation (obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PerformanceCurve",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Obsolete: an unfinished variant of the head curve. A pump that uses it cannot be built, because <code>head_start</code> has no value. It is kept so that older models that name it still load and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PerformanceCurve</code>.</p>
</html>"));
end PerformanceCurvenew;
