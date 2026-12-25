within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaseClasses.SinglePhase;
model Nu_DittusBoelter "Dittus Boelter | Turbulent | A*Re^alpha*Pr^beta"
  extends PartialHeatTransferCorrelation;

  input Real A = 0.023 "Multiplication value" annotation(Dialog(group="Inputs"));
  input Real alpha = 0.8 "Exponent to Reynolds number" annotation(Dialog(group="Inputs"));
  input Real beta = 0.4 "Exponent to Prandtl number" annotation(Dialog(group="Inputs"));

equation
  Nu = A*Re^alpha*Pr^beta;

  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Dittus-Boelter correlation for developed turbulent flow in a smooth tube.</p>
<h4>Equations</h4>
<pre>Nu = A*Re^alpha*Pr^beta</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The range and the scatter are on the page of <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter\">the function Nu_DittusBoelter</a>.</li>
<li>The default <code>beta = 0.4</code> is for a fluid that is heated. For a fluid that is cooled, set 0.3.</li>
</ul>
</html>"));
end Nu_DittusBoelter;
