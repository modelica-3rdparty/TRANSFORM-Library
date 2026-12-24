within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
function fRe2_SinglePhase_2Region "f*Re^2 | Laminar and turbulent | Local | Fully developed | Circular"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.Length dimension "Hydraulic diameter";
  input SI.Length roughness "Average height of surface asperities";
  input SI.ReynoldsNumber Re_center "Re smoothing transition center";
  input SI.ReynoldsNumber Re_width "Re smoothing transition width";
  output SItf.NonDim fRe2 "Friction factor*Re^2";
protected
  SItf.NonDim fRe2_lam=
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_Laminar_Local_Developed_Circular(
       Re) "Laminar Friction factor";
  SItf.NonDim fRe2_turb=
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_Turbulent_Local_Developed_SwameeJain(
      Re,
      dimension,
      roughness) "Turbulent Friction factor";
algorithm
   fRe2 := TRANSFORM.Math.spliceTanh(
     fRe2_turb,
     fRe2_lam,
     Re - Re_center,
     Re_width);
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Friction factor times the square of the Reynolds number for a circular pipe from laminar to turbulent flow: laminar below <code>Re_center - Re_width</code>, turbulent by <code>fRe2_Turbulent_Local_Developed_SwameeJain</code> above <code>Re_center + Re_width</code>, and a smooth change between them. The pressure loss of a pipe is <code>fRe2*length*mu^2/(2*rho*D^3)</code>.</p>
</html>"));
end fRe2_SinglePhase_2Region;
