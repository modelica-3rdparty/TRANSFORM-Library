within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
function fRe2_Laminar_Local_Developed_Circular
  "f*Re^2 | Laminar | Local | Fully Developed | Circular"
  input SI.ReynoldsNumber Re "Reynolds number";
  output SItf.NonDim fRe2 "Friction factor*Re^2";
algorithm
    fRe2 :=64*Re;
  annotation (Documentation(info="<html>
<p>Friction factor times the square of the Reynolds number for developed laminar flow in a circular pipe, <code>64*Re</code> (Hagen-Poiseuille). The pressure loss of a pipe is <code>fRe2*length*mu^2/(2*rho*D^3)</code>, which has a finite slope at zero flow. For other sections, use <code>fRe2_Laminar_Local_Developed_MultipleShapes</code>.</p>
</html>"));
end fRe2_Laminar_Local_Developed_Circular;
