cd(fileparts(mfilename('fullpath')))  % このスクリプトのフォルダに移ります（教科書のコードにはない行です）
options = optimoptions('fsolve', 'Display', 'iter');
x0 = [-0.5; -0.5];
x_sol = fsolve(@func_ex1, x0, options)