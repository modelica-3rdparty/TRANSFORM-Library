within TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
partial model PartialMethod "Base model of the relations with one formula for C_r > 0"
  extends PartialEffectivenessNTU;
  SItf.NonDim method "Effectiveness or NTU from the formula for C_r > 0";
  parameter Boolean epsilonMethod=true
    "= true to use the formula epsilon = f(NTU), false NTU = f(epsilon)"
    annotation (Dialog(tab="Advanced"));
equation
  if epsilonMethod then
    epsilon = Math.spliceTanh(
      method,
      1 - exp(-NTU),
      C_r,
      0.01);
  else
    NTU = Math.spliceTanh(
      method,
      -log(1 - epsilon),
      C_r,
      0.01);
  end if;
  annotation (
    defaultComponentName="effectivenessNTU",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)));
end PartialMethod;
