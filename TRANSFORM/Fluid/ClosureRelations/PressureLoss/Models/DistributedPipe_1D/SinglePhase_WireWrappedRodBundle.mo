within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
model SinglePhase_WireWrappedRodBundle "Single Phase | Hexagonal rod bundle with wire spacers | Cheng-Todreas"
  extends SinglePhase_Developed_2Region_Simple(final fRe2=
        {TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_WireWrappedRodBundle(
        Res[i],
        C_lam,
        C_turb,
        Re_lam_bundle,
        Re_turb_bundle) for i in 1:nFM});
  parameter SI.Length D_rod "Rod diameter" annotation (Dialog(group="Rod bundle"));
  parameter SI.Length D_wire "Wire diameter, 0 for bare rods" annotation (Dialog(group="Rod bundle"));
  parameter SI.Length pitch=D_rod + D_wire "Distance between the rod centers" annotation (Dialog(group="Rod bundle"));
  parameter SI.Length lead "Axial length of one turn of the wire, not used for bare rods" annotation (Dialog(group="Rod bundle"));
  parameter SI.Length distance_wall=pitch "Rod diameter plus gap between an outer rod and the duct wall"
    annotation (Dialog(group="Rod bundle"));
  parameter Real nChannels[3] "Number of interior, edge and corner channels in the pipe: {1,0,0} for one interior channel, {6*n^2,6*n,6} for a bundle with n rings of rods"
    annotation (Dialog(group="Rod bundle"));
  final parameter Real C_lam(fixed=false) "f*Re in laminar flow";
  final parameter Real C_turb(fixed=false) "f*Re^0.18 in turbulent flow";
  final parameter SI.ReynoldsNumber Re_lam_bundle(fixed=false) "End of laminar flow";
  final parameter SI.ReynoldsNumber Re_turb_bundle(fixed=false) "Begin of turbulent flow";
initial equation
  (C_lam,C_turb,Re_lam_bundle,Re_turb_bundle) = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.coefficients_WireWrappedRodBundle(
    D_rod,
    D_wire,
    pitch,
    lead,
    distance_wall,
    nChannels);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Friction of the flow along the rods of a hexagonal bundle with a wire wound around each rod, plus static head. The friction factor is that of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_WireWrappedRodBundle\">fRe2_WireWrappedRodBundle</a>, with its range and its sources.</p>
<h4>Use</h4>
<ul>
<li>Give the geometry of the pipe the flow area and the wetted perimeter of the same channels, from <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.channels_WireWrappedRodBundle\">channels_WireWrappedRodBundle</a>.</li>
<li><code>Re_lam</code>, <code>Re_turb</code> and the roughness have no effect.</li>
</ul>
</html>"));
end SinglePhase_WireWrappedRodBundle;
