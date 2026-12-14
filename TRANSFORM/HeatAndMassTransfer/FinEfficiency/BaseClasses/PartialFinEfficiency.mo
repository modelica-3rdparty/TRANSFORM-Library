within TRANSFORM.HeatAndMassTransfer.FinEfficiency.BaseClasses;
partial model PartialFinEfficiency "Base fin efficiency model"
  SI.Efficiency eta "Fin efficiency";
  Modelica.Blocks.Interfaces.RealOutput y(unit="1") "Fin efficiency"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
equation
  y = eta;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{-150,152},{150,112}},
          textString="%name",
          textColor={0,0,255})}),                                Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the fin models. Each gives a fin efficiency <code>eta</code> and the <code>surfaceArea</code> it belongs to: pass both to <code>Resistances.Heat.Fin</code>. <code>surfaceArea</code> is that of one fin: multiply it by the number of fins.</p>
</html>"));
end PartialFinEfficiency;
