within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaseClasses.SinglePhase;
model Nu_PowerLaw "Power law with a constant | A*Re^alpha*Pr^beta + D"
  extends PartialHeatTransferCorrelation;

  input Real A = 0.023 "Multiplication value" annotation(Dialog(group="Inputs"));
  input Real alpha = 0.8 "Exponent to Reynolds number" annotation(Dialog(group="Inputs"));
  input Real beta = 0.4 "Exponent to Prandtl number" annotation(Dialog(group="Inputs"));
  input Real D = 0 "Constant part of the Nusselt number" annotation(Dialog(group="Inputs"));

equation
  Nu = A*Re^alpha*Pr^beta + D;

  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Nusselt number as a power law of the Reynolds and the Prandtl number with a constant part, for a correlation whose numbers you give.</p>
<h4>Equations</h4>
<pre>Nu = A*Re^alpha*Pr^beta + D</pre>
<h4>Use</h4>
<ul>
<li>With the defaults it is the Dittus-Boelter correlation for a fluid that is heated.</li>
<li>Many correlations for liquid metals have this form with <code>alpha = beta</code>, a power of the Peclet number <code>Re*Pr</code>, and <code>D</code> for conduction. Liquid metal in a round tube at constant heat flux, for example: <code>A = 0.025, alpha = 0.8, beta = 0.8, D = 7</code> [ElWakil1993].</li>
</ul>
<h4>References</h4>
<p>[ElWakil1993] El-Wakil, M. M. <i>Nuclear Heat Transport</i>. 1993.</p>
</html>"));
end Nu_PowerLaw;
