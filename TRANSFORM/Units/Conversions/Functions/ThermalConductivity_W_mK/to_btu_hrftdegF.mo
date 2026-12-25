within TRANSFORM.Units.Conversions.Functions.ThermalConductivity_W_mK;
function to_btu_hrftdegF
  "Thermal Conductivity: [W/(m*K)] -> [btu(IT)/(hr*ft*F)]"
  extends BaseClasses.to;
algorithm
  y := u*1/1.7307346663714;
  annotation (Documentation(info="<html>
<p>Converts a thermal conductivity from W/(m.K) to Btu/(h.ft.degF): <code>y = u/1.7307346663714</code>. The Btu is that of the International Table, 1055.05585262 J.</p>
</html>"));
end to_btu_hrftdegF;
