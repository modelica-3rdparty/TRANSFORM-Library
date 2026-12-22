within TRANSFORM.HeatExchangers.Utilities.Functions;
function LMTD
  "Log mean temperature difference from the four end temperatures"
  extends Modelica.Icons.Function;
  input SI.Temperature T_hi "Hot stream inlet temperature";
  input SI.Temperature T_ho "Hot stream outlet temperature";
  input SI.Temperature T_ci "Cold stream inlet temperature";
  input SI.Temperature T_co "Cold stream outlet temperature";
  input Boolean counterCurrent "= true for counter flow, false for parallel flow";
  output SI.TemperatureDifference dT_lm "Log mean temperature difference";
  output SI.TemperatureDifference dT_1 "Temperature difference at the hot inlet end";
  output SI.TemperatureDifference dT_2 "Temperature difference at the hot outlet end";
protected
  SI.TemperatureDifference dT_small = 1;
algorithm
  if counterCurrent then
    dT_1 :=T_hi - T_co;
    dT_2 :=T_ho - T_ci;
  else
    dT_1 :=T_hi - T_ci;
    dT_2 :=T_ho - T_co;
  end if;
   dT_lm :=smooth(1, if abs(dT_1 - dT_2) <= 1e-4 then 0.5*(dT_1 + dT_2)
                    else (dT_1 - dT_2)/log(max(0.000001,dT_1/dT_2)));
  annotation (Documentation(info="<html>
<p>Log mean temperature difference from the inlet and outlet temperatures of the two fluids. <a href=\"modelica://TRANSFORM.HeatExchangers.Utilities.Functions.logMean\">logMean</a> takes the two end differences instead and is meant for equations, where these may become equal or change sign while the tool solves.</p>
</html>"));
end LMTD;
