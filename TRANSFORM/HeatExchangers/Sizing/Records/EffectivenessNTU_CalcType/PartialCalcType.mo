within TRANSFORM.HeatExchangers.Sizing.Records.EffectivenessNTU_CalcType;
partial record PartialCalcType "Base record for a choice of given and calculated quantities"
  extends TRANSFORM.Icons.Record;
  annotation (defaultComponentName="calcType",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base class for the choice in <a href=\"modelica://TRANSFORM.HeatExchangers.Sizing.Sizing_EffectivenessNTU\">Sizing_EffectivenessNTU</a> of which quantities are given and which are calculated.</p>
</html>"));
end PartialCalcType;
