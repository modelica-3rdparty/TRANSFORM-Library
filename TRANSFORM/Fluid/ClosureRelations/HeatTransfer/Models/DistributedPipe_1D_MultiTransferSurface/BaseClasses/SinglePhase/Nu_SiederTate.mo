within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaseClasses.SinglePhase;
model Nu_SiederTate "Sieder-Tate | Turbulent | A*Re^alpha*Pr^beta*(mu_b/mu_w)^delta"
  extends PartialHeatTransferCorrelation;

  input Real A = 0.027 "Multiplication value" annotation(Dialog(group="Inputs"));
  input Real alpha = 0.8 "Exponent to Reynolds number" annotation(Dialog(group="Inputs"));
  input Real beta = 1/3 "Exponent to Prandtl number" annotation(Dialog(group="Inputs"));
  input Real delta = 0.14 "Exponent to bulk-to-wall viscosity ratio" annotation(Dialog(group="Inputs"));

  SI.DynamicViscosity mu_wall=Medium.dynamicViscosity(state_wall) "Dynamic viscosity at the wall temperature";

equation
  Nu = A*Re^alpha*Pr^beta*(mediaProps.mu/mu_wall)^delta;

  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Sieder-Tate correlation for developed turbulent flow in a smooth tube, corrected for the viscosity at the wall. For liquids with a large temperature difference between wall and fluid [Lienhard2024, p. 368].</p>
<h4>Equations</h4>
<pre>Nu = A*Re^alpha*Pr^beta*(mu/mu_wall)^delta</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Only <code>mu_wall</code> is taken at the wall temperature, all other properties at the bulk temperature.</li>
<li>For a liquid, keep the wall below the boiling point: above it the viscosity at the wall is that of vapor, and the run can stop there.</li>
<li>The default factor <code>A</code> is 0.027; [Lienhard2024, Eq. 7.40] gives 0.023.</li>
</ul>
<h4>References</h4>
<p>[Lienhard2024] Lienhard, J. H. V and Lienhard, J. H. IV. <i>A Heat Transfer Textbook</i>, 6th edition. Phlogiston Press, 2024. https://ahtt.mit.edu</p>
</html>"));
end Nu_SiederTate;
