within TRANSFORM.HeatExchangers.Sizing.Records.EffectivenessNTU_CalcType;
partial record PartialCalcType "Base record for a choice of given and calculated quantities"
  extends TRANSFORM.Icons.Record;
  annotation (defaultComponentName="calcType",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialCalcType;
