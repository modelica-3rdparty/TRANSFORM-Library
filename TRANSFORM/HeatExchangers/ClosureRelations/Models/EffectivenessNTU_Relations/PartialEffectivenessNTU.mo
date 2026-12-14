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
</html>"));
end PartialEffectivenessNTU;
