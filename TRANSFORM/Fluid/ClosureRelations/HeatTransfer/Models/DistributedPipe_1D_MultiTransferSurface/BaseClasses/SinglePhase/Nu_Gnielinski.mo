within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaseClasses.SinglePhase;
model Nu_Gnielinski "Gnielinski | Turbulent | (f/8)*(Re-1000)*Pr/(1+12.7*(f/8)^0.5*(Pr^(2/3)-1))"
  extends PartialHeatTransferCorrelation;

  Real f "Friction factor (Darcy)";

equation
  // Re is held at 1000, where Nu is zero: the logarithm has no value at zero flow
  f = (0.79*log(max(Re,1000))-1.64)^(-2);
  Nu = (f/8)*(max(Re,1000)-1000)*Pr/(1+12.7*(f/8)^0.5*(Pr^(2/3)-1));

  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Gnielinski correlation for developed turbulent flow in a smooth tube [Lienhard2024, Eq. 7.41 and 7.42].</p>
<h4>Equations</h4>
<pre>Nu = (f/8)*(Re - 1000)*Pr/(1 + 12.7*sqrt(f/8)*(Pr^(2/3) - 1))
f = (0.79*log(Re) - 1.64)^(-2)</pre>
<p>The source writes <code>1.82*log10(Re)</code> in the friction factor, which is <code>0.790*log(Re)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Range of the source: Reynolds number 2300 to 5e6, Prandtl number 0.6 to 1e5.</li>
<li>The Nusselt number is zero at a Reynolds number of 1000 and below.</li>
<li>The friction factor is that of a smooth tube; the roughness of the pipe has no effect.</li>
</ul>
<h4>References</h4>
<p>[Lienhard2024] Lienhard, J. H. V and Lienhard, J. H. IV. <i>A Heat Transfer Textbook</i>, 6th edition. Phlogiston Press, 2024. https://ahtt.mit.edu</p>
</html>"));
end Nu_Gnielinski;
