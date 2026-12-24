within TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
partial model PartialEffectivenessNTU "Base model of the effectiveness-NTU relations"
  input SI.ThermalConductance C_1 "Stream 1 heat capacity rate"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.ThermalConductance C_2 "Stream 2 heat capacity rate"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.ThermalConductance C_min=min(C_1, C_2) "Smaller of the two heat capacity rates"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.ThermalConductance C_max=max(C_1, C_2) "Larger of the two heat capacity rates"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SItf.NonDim C_r=C_min/C_max "Ratio of C_min to C_max"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SItf.NonDim u "Given quantity, NTU or effectiveness; see inputNTU"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input Boolean reversed=false "= true if one of the two streams flows against its design direction"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  parameter Boolean inputNTU=true "= true if NTU is given (u = NTU), false if the effectiveness is"
    annotation (Dialog(tab="Internal Interface"));
  SItf.NonDim epsilon "Effectiveness";
  SItf.NonDim NTU "Number of transfer units";
  SItf.NonDim y(start=y_start) "Calculated quantity, the other one of NTU and effectiveness";
  parameter SItf.NonDim y_start=1
    "Start value of y"
    annotation (Dialog(tab="Initialization"));
equation
  if inputNTU then
    u = NTU;
    y = epsilon;
  else
    u = epsilon;
    y = NTU;
  end if;
  annotation (
    defaultComponentName="effectivenessNTU",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the effectiveness-NTU relations of a heat exchanger. It holds the two heat capacity rates, their ratio, and which of the effectiveness and the number of transfer units is given; a model for one flow arrangement adds the relation between the two.</p>
<h4>Equations</h4>
<pre>epsilon = Q_flow/(C_min*(T_hot_in - T_cold_in))
NTU = UA/C_min</pre>
<h4>Use</h4>
<ul>
<li>With <code>inputNTU = true</code> give <code>NTU</code> as <code>u</code> and read <code>epsilon</code>; with <code>false</code> the other way round.</li>
<li>A heat capacity rate is the magnitude of the mass flow rate times the specific heat capacity. The two rates must be greater than zero, unless <code>C_min</code>, <code>C_max</code> and <code>C_r</code> are given too.</li>
<li><code>reversed</code> tells the relation that one stream alone flows against its design direction, which turns counter flow into parallel flow and the reverse.</li>
</ul>
</html>"));
end PartialEffectivenessNTU;
