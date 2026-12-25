within TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Models;
model Ideal "Ideal | Wall at the fluid concentration"
  extends PartialIdeal(Ds_ab =     fill(1,nMT, nC));
equation
  alphasM =Modelica.Constants.inf*ones(nMT, nC);
  Shs =Modelica.Constants.inf*ones(nMT, nC);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Mass transfer without resistance: the concentrations at the wall are those of the fluid. The connected components decide how much flows.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The mass transfer coefficients and the Sherwood numbers are reported as infinite, and the Schmidt numbers have no meaning. Do not use them in other equations.</li>
</ul>
</html>"));
end Ideal;
