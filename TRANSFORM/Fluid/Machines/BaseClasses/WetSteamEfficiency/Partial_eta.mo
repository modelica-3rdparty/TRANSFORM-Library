within TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency;
partial model Partial_eta "Base model for steam turbine efficiency"
 input SItf.NonDim x_abs_in "Inlet steam quality";
 input SItf.NonDim x_abs_out "Outlet steam quality";
  parameter SI.Efficiency eta_nominal = 0.85 "Isentropic efficiency with dry steam";
  SI.Efficiency eta "Isentropic efficiency";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Partial_eta;
