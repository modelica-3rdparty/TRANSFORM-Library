within TRANSFORM.HeatExchangers;
model UAdT_lm "Log mean temperature difference model without fluid ports"
  parameter String calcType = "U" "Variable to be calculated" annotation(choices(choice="U",choice="surfaceArea"));
  parameter Boolean counterCurrent = true "= true for counter flow, false for parallel flow";
  input SI.Temperature Ts_h[2] "Hot side temperature {inlet, outlet}" annotation(Dialog(group="Inputs"));
  input SI.Temperature Ts_c[2] "Cold side temperature {inlet, outlet}" annotation(Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_flow "Heat flow rate, with either sign" annotation(Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer U_input = 0 "Overall heat transfer coefficient" annotation(Dialog(group="Inputs",enable=calcType=="surfaceArea"));
  input SI.Area surfaceArea_input = 0 "Reference heat transfer surface area" annotation(Dialog(group="Inputs",enable=calcType=="U"));
  SI.TemperatureDifference dT_lm "Log-mean temperature difference";
  SI.TemperatureDifference dTs[2] "Temperature differences for dT_lm";
  SI.Area surfaceArea "Reference heat transfer surface area";
  SI.CoefficientOfHeatTransfer U "Overall heat transfer coefficient";
  SI.ThermalConductance UA "Overall heat transfer conductance";
equation
  if calcType == "U" then
    surfaceArea = surfaceArea_input;
  elseif calcType == "surfaceArea" then
    U = U_input;
  end if;
  abs(Q_flow) = U*surfaceArea*dT_lm;
  UA = U*surfaceArea;
  // Equal end differences give 0/0 in the log mean; its limit is their mean.
  dT_lm = noEvent(if abs(dTs[2] - dTs[1]) <= 1e-4 then 0.5*(dTs[1] + dTs[2])
     else (dTs[2] - dTs[1])/log(dTs[2]/dTs[1]));
  if counterCurrent then
    dTs[1] = Ts_h[1] - Ts_c[2];
    dTs[2] = Ts_h[2] - Ts_c[1];
  else
    dTs[1] = Ts_h[1] - Ts_c[1];
    dTs[2] = Ts_h[2] - Ts_c[2];
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-40,40},{40,-40}},
          lineColor={0,0,0},
          fillColor={215,215,215},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-140,92},{140,52}},
          textString="%name",
          textColor={0,0,255}),
        Text(
          extent={{-40,10},{40,-10}},
          textColor={0,0,0},
          textString="UA*dT_lm")}),                              Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Log mean calculation from four given temperatures and a given heat flow, without fluid ports: it gives the overall coefficient of a known area, or the area for a known coefficient. The temperatures and the heat flow are not checked against each other. For an exchanger in a fluid loop, use <a href=\"modelica://TRANSFORM.HeatExchangers.LMTD_HX_A\">LMTD_HX_A</a> or <a href=\"modelica://TRANSFORM.HeatExchangers.LMTD_HX_UA\">LMTD_HX_UA</a>; for cross flow or several shells, <a href=\"modelica://TRANSFORM.HeatExchangers.Sizing.Sizing_EffectivenessNTU\">Sizing_EffectivenessNTU</a>.</p>
</html>"));
end UAdT_lm;
