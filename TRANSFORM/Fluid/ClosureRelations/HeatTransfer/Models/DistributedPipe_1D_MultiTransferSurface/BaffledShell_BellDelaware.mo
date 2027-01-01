within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model BaffledShell_BellDelaware "Bell-Delaware (VDI) | Baffled shell side | f_G*f_L*f_B*f_P*f_A*Nu_row"
  extends PartialSinglePhase;
  parameter TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  TRANSFORM.Fluid.ClosureRelations.Geometry.Models.BaffledShell_Sizes shellSizes(final shell=shell) "Derived sizes and checks";
  SI.ReynoldsNumber Res_shell[nHT] "Reynolds number in the empty shell, based on half the tube circumference";
protected
  final parameter SI.Length length_flow=Modelica.Constants.pi/2*shell.d_o "Flow length around a tube";
equation
  for i in 1:nHT loop
    Res_shell[i] = abs(m_flows[i])*length_flow/(shell.D_i*shell.S*mediaProps[i].mu);
    for j in 1:nSurfaces loop
      Nus[i, j] = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BellDelaware_BaffledShell(
        shell,
        Res_shell[i],
        Prs[i],
        Medium.prandtlNumber(states_wall[i, j]));
      alphas[i, j] = Nus[i, j]*mediaProps[i].lambda/length_flow;
    end for;
  end for;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer on the shell side of a shell-and-tube heat exchanger with single-segmental baffles, by the Bell-Delaware method in the form of Gaddis and Gnielinski [Gaddis2010]. Choose it as <code>HeatTransfer_shell</code> of <code>GenericDistributed_HX</code>, together with the flow model of the same name. The equations and the range of validity are on the page of the function <code>Nu_BellDelaware_BaffledShell</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The method gives one average coefficient for the whole shell. Each volume uses it with its own flow and properties; windows, baffle spaces and end spaces are not told apart. The coefficient and the pressure loss hardly depend on the number of volumes, but the heat flow does, as in every heat exchanger divided along its length: use enough volumes to follow the temperatures.</li>
<li>The method gives 33 to 37 % more than the coefficient measured on a shell of 200 mm with 85 tubes [Cieslinski2026]. <code>CF</code> scales the heat flow where a measurement is at hand.</li>
<li>For a liquid, keep the wall below the boiling point: above it the Prandtl number at the wall is that of vapor, and the run can stop there.</li>
<li>Tube passes are out of scope: <code>GenericDistributed_HX</code> has one tube pass.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Enter the dimensions once in a <code>BaffledShell</code> record and give it as <code>shell</code> to this model and to the flow model.</li>
<li>Use <code>ShellAndTubeHX</code> as geometry. The area of the tubes and the fluid held in the shell come from it, not from the record.</li>
</ul>
<h4>References</h4>
<p>[Gaddis2010] Gaddis, E. S. and Gnielinski, V. In: <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
<p>[Cieslinski2026] Cieslinski, J. T. et al. <i>Heat Transfer and Pressure Drop in a Shell-and-Tube Heat Exchanger with Segmental Baffles</i>. Energies 19(7), 1760, 2026. https://doi.org/10.3390/en19071760</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/BaffledShell_BellDelaware.html\">Heat transfer in a shell with baffles, Bell-Delaware</a> (web page).</p>
</html>"));
end BaffledShell_BellDelaware;
