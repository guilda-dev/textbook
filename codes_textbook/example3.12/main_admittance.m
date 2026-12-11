cd(fileparts(mfilename('fullpath')))  % このスクリプトのフォルダに移ります（教科書のコードにはない行です）
a_branch = cell(2, 1);
a_branch{1} = branch(1, 2, 1.3652-11.6040j);
a_branch{2} = branch(2, 3, -10.5107j);

Y = get_admittance_matrix(3, a_branch)