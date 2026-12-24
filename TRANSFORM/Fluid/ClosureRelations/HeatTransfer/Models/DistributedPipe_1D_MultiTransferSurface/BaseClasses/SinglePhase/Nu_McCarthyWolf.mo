within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaseClasses.SinglePhase;
model Nu_McCarthyWolf "McCarthy-Wolf | Turbulent | A*Re^alpha*Pr^beta*(Tw/Tb)^gamma"
  extends PartialHeatTransferCorrelation;

  input Real A =  0.025 "Multiplication value" annotation(Dialog(group="Inputs"));
  input Real alpha =  0.8   "Exponent to Reynolds number" annotation(Dialog(group="Inputs"));
  input Real beta =  0.4   "Exponent to Prandtl number" annotation(Dialog(group="Inputs"));
  input Real gamma = -0.55  "Exponent to wall-to-bulk temperature ratio" annotation(Dialog(group="Inputs"));

  SI.Temperature T_wall = Medium.temperature(state_wall) "Wall temperature";

equation
  Nu = A*Re^alpha*Pr^beta*(T_wall/mediaProps.T)^gamma;

  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>McCarthy-Wolf correlation for turbulent flow of a gas in a tube whose wall is much hotter than the gas [McCarthy1960, Eq. 25].</p>
<h4>Equations</h4>
<pre>Nu = A*Re^alpha*Pr^beta*(T_wall/T)^gamma</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The properties in <code>Re</code> and <code>Pr</code> are those at the bulk temperature <code>T</code>.</li>
<li>The experiments were made with hydrogen and helium in smooth heated tubes, at bulk Reynolds numbers from 4000 to 1500000 and temperature ratios from 1.6 to 11.1 [McCarthy1960, abstract].</li>
</ul>
<h4>References</h4>
<p>[McCarthy1960] McCarthy, J. R. and Wolf, H. <i>The Heat Transfer Characteristics of Gaseous Hydrogen and Helium</i>. Report RR-60-12, 1960. https://www.osti.gov/biblio/4842792</p>
</html>"));
end Nu_McCarthyWolf;
