within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models;
model Ideal "Ideal | Wall at the fluid temperature"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.PartialIdeal;
equation
  alphas =Modelica.Constants.inf*ones(nHT);
  Nus =Modelica.Constants.inf*ones(nHT);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer without resistance: the wall has the temperature of the fluid. The connected components decide how much heat flows.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The heat transfer coefficient and the Nusselt number are reported as infinite. Do not use them in other equations.</li>
</ul>
</html>"));
end Ideal;
