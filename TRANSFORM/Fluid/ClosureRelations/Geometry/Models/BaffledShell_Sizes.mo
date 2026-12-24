within TRANSFORM.Fluid.ClosureRelations.Geometry.Models;
model BaffledShell_Sizes "Derived sizes and checks of a baffled shell"
  parameter Records.BaffledShell shell "Shell, baffles and tubes";
  final parameter SI.Length e = Functions.gap_TubeRow(shell.toggleStaggered, shell.d_o, shell.s1, shell.s2) "Narrowest gap between neighboring tubes";
  final parameter SI.Length L_E = 2*shell.e1 + shell.nes*e "Sum of the gaps along the center line";
  final parameter SI.Area crossArea_cross = shell.S*L_E "Flow area between the tubes in one baffle spacing";
  final parameter SI.Area crossArea_window = Functions.crossArea_BaffleWindow(shell.d_o, shell.D_i, shell.D_l, shell.H, shell.n_W) "Free flow area of one window";
  final parameter SI.Area crossArea_leakage = Modelica.Constants.pi/4*((shell.D_i^2 - shell.D_l^2)*(1 - Modelica.Math.acos(1 - 2*shell.H/shell.D_l)/Modelica.Constants.pi)
     + (shell.n_T - shell.n_W/2)*(shell.d_B^2 - shell.d_o^2)) "Gaps of one baffle to the shell and to its tubes";
  final parameter SItf.NonDim R_L = crossArea_leakage/crossArea_cross "Leakage over cross flow area";
  final parameter SItf.NonDim R_B = shell.S*max(0, shell.D_i - shell.DB - e)/crossArea_cross "Bypass over cross flow area";
protected
  parameter SI.Length s_min = if shell.toggleStaggered then min(shell.s1, sqrt((shell.s1/2)^2 + shell.s2^2)) else min(shell.s1, shell.s2) "Smallest distance between tube centers";
equation
  assert(s_min > shell.d_o, "Baffled shell: the tubes touch or overlap. Set s1 and s2 so that the distance between tube centers is larger than d_o.");
  assert(shell.d_B >= shell.d_o, "Baffled shell: the tube holes in the baffles (d_B) are smaller than the tubes (d_o).");
  assert(shell.D_l <= shell.D_i and shell.DB <= shell.D_i and shell.D_BE <= shell.D_i, "Baffled shell: D_l, DB and D_BE must not be larger than the inside shell diameter D_i.");
  assert(shell.H > 0 and shell.H < 0.5*shell.D_l, "Baffled shell: the baffle cut H must be between 0 and half of the baffle diameter D_l.");
  assert(shell.n_W <= shell.n_T and shell.n_T*shell.d_o^2 < shell.D_i^2, "Baffled shell: n_W counts part of the tubes n_T, and all tubes must fit into the shell.");
  assert(crossArea_window > 0, "Baffled shell: the tubes n_W leave no free area in the windows. n_W counts both windows together.");
  assert(shell.nes > 0 and shell.n_MR > 0 and shell.n_MRE > 0, "Baffled shell: nes, n_MR and n_MRE must be larger than 0.");
  assert(shell.S/shell.D_i >= 0.2 and shell.S/shell.D_i <= 1, "Baffled shell: S/D_i is outside the range of the method, 0.2 to 1.", level=AssertionLevel.warning);
  assert(shell.H/shell.D_i >= 0.15 and shell.H/shell.D_i <= 0.4, "Baffled shell: H/D_i is outside the range of the method, 0.15 to 0.4.", level=AssertionLevel.warning);
  assert(s_min/shell.d_o >= 1.2 and s_min/shell.d_o <= 2, "Baffled shell: the tube pitch over d_o is outside the range of the method, 1.2 to 2.", level=AssertionLevel.warning);
  assert(shell.D_i/shell.d_o > 10, "Baffled shell: D_i/d_o is outside the range of the method, above 10.", level=AssertionLevel.warning);
  assert(R_B <= 0.5, "Baffled shell: the bypass area R_B is outside the range of the method, at most 0.5.", level=AssertionLevel.warning);
  annotation (defaultComponentName="shellSizes", Documentation(info="<html>
<p>Flow areas that follow from a <code>BaffledShell</code> record, and checks of its entries. The heat transfer and flow models <code>BaffledShell_BellDelaware</code> contain it: entries that cannot belong together stop the run, and proportions outside the range of the method give a warning.</p>
</html>"));
end BaffledShell_Sizes;
