within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head;
model PerformanceCurve
  "Spline | Head from V_flow | User specified points"
  extends PartialFlowChar;
  parameter SI.VolumeFlowRate V_flow_curve[:]={0,V_flow_nominal,1.5*
      V_flow_nominal}
    "Volume flow rate at each point (single pump)";
  parameter SI.Height head_curve[size(V_flow_curve, 1)]={2*head_nominal,
      head_nominal,0} "Head at each point";
  final parameter Real d_curve[size(V_flow_curve, 1)]=
      TRANSFORM.Math.splineDerivatives(
      x=V_flow_curve,
      y=head_curve,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=head_curve, strict=false))
    "Spline slope at each point";
  Real s(start=V_flow_start/unit_V_flow)
    "Curvilinear abscissa for the flow curve in parametric form (either volume flow rate or head)";
  final parameter SI.Height head_start=
      TRANSFORM.Math.PerformanceCurve(
      V_flow_start,
      V_flow_curve,
      head_curve,
      d_curve,
      N_nominal/N_nominal) "Head at V_flow_start and nominal speed";
protected
  Real r_D_flow=(diameter/diameter_nominal)^n_D
    "Affinity law: how flow scales with the impeller diameter";
  constant SI.Height unit_head=1;
  constant SI.VolumeFlowRate unit_V_flow=1;
equation
  if checkValve then
    V_flow = homotopy(if s > 0 then s else 0, s);
    //V_flow = homotopy(TRANSFORM.Math.spliceTanh(V_flow,0,s,0.001),s);
  else
    s = 0;
  end if;
  if checkValve then
    head = homotopy(if s > 0 then affinityLaw*
      TRANSFORM.Math.PerformanceCurve(
            V_flow/r_D_flow,
            V_flow_curve,
            head_curve,
            d_curve,
            N/N_nominal) else affinityLaw*
      TRANSFORM.Math.PerformanceCurve(
            0,
            V_flow_curve,
            head_curve,
            d_curve,
            N/N_nominal) - s*unit_head, N/N_nominal*(
      TRANSFORM.Math.PerformanceCurve(
            0,
            V_flow_curve,
            head_curve,
            d_curve,
            N/N_nominal) + head_start*V_flow));
  else
    head = homotopy(affinityLaw*
      TRANSFORM.Math.PerformanceCurve(
            V_flow/r_D_flow,
            V_flow_curve,
            head_curve,
            d_curve,
            N/N_nominal), affinityLaw*(
      TRANSFORM.Math.PerformanceCurve(
            0,
            V_flow_curve,
            head_curve,
            d_curve,
            N/N_nominal) + head_start*V_flow));
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Head from a cubic spline through the points of <code>V_flow_curve</code> and <code>head_curve</code>, scaled by the affinity laws. Outside the points it continues as a straight line, so give points over the whole range of flow the pump will see.</p>
</html>"));
end PerformanceCurve;
