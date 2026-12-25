within TRANSFORM.HeatExchangers.BaseClasses;
record Summary "Summary of the thermal resistances"
  extends Icons.Record;
  SI.ThermalResistance R_shell "Thermal resistance between shell and wall" annotation (Dialog(group="Inputs"));
  SI.ThermalResistance R_tubeWall "Thermal resistance through the wall" annotation (Dialog(group="Inputs"));
  SI.ThermalResistance R_tube "Thermal resistance between tube and wall" annotation (Dialog(group="Inputs"));
  annotation (
    defaultComponentName="summary",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Thermal resistances of a heat exchanger collected for plots: shell side, wall and tube side. The largest one limits the heat transfer. The heat exchanger model fills it as <code>summary</code>; it adds nothing to the equations.</p>
<p>The shell and tube side values are those of convection alone: an added resistance <code>R_add</code> of the heat transfer models and radiation are left out. The sum of the three is the resistance from fluid to fluid only if the coefficients are the same along the exchanger.</p>
</html>"));
end Summary;
