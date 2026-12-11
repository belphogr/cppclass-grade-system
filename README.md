# student-grade-manager
C++课程两人小组项目：学生成绩管理系统

## Windows 双击运行

拉取仓库后，在项目根目录双击 [run-console.cmd](run-console.cmd) 或 [run-qt.cmd](run-qt.cmd)。脚本会编译对应版本并启动，两个版本都使用本项目的 `data/`。

两版需要 CMake、MinGW g++，以及 Ninja 或 MinGW 自带的 `mingw32-make`。Qt 版另需 Qt 6 的 MinGW 64 位桌面套件（含 Widgets）。脚本会查找 PATH 和常见的 Qt 安装目录。Qt 安装在其他位置时，可以把 `Qt6_ROOT` 设为对应的 `mingw_64` 套件目录。编译器装在其他位置时，可以把 `GRADE_MINGW_BIN` 设为包含 `g++.exe` 的目录。

## 演示账号

控制台版和 Qt 版共用根目录的 [`data/`](data/)。以下为虚构演示数据，初始密码均为 `123456`。

| 账号 | 可以演示的范围 |
| --- | --- |
| `admin01` | 管理全部班级、账号、日志和备份 |
| `teacher01` | 任课班级 `C01` |
| `teacher02` | 任课班级 `C02` |
| `teacher03` | 同时负责 `C02`、`C03` |
| `teacher04` | 可以登录，尚未分配班级 |
| `student01`–`student04` | `C01` 的学生 |
| `student05`–`student08` | `C02` 的学生 |
| `student09`–`student12` | `C03` 的学生 |
| `student_disabled` | 已禁用，输入正确密码也无法登录 |

## 演示用例

| 场景 | 操作 | 初始数据上的预期结果 |
| --- | --- | --- |
| 个人成绩总览 | `student01` 查看成绩 | 有五门课，总分 436.5、均分 87.3 |
| 未录入与不及格 | `student04` 查看课程进度；`teacher01` 查看 `C01` 的 `CPP` 待关注名单 | `S004` 的 `CPP` 未录入；名单还包含 `S003` 的 59.5 分 |
| 并列排名与图表 | `teacher01` 查看 `C01` 的 `CPP` 单科排名，或导出该科成绩图表 | `S001`、`S002` 并列第 1，`S003` 第 3；已录入 3 人，及格率 66.67% |
| 改分影响预演 | `teacher01` 预演把 `C01 / S003 / CPP` 从 59.5 改为 95，查看后取消 | 排名第 3 → 第 1，及格率 66.67% → 100%，取消后仍为 59.5 分 |
| 跨班限制与分数边界 | `teacher01` 尝试给 `S005` 录分；`teacher02` 查看 `C02` 的 `CPP` 成绩 | 跨班录入被拒；`C02` 有 100、60、0 和 76.5 分 |
| 批量导入成绩 | `teacher01` 对 `C01` 先选[跨班样例](demo/grades-c01-cross-class.txt)，再选[有效样例](demo/grades-c01-valid.txt) | 跨班样例整批拒绝，有效样例为 `S004` 补录两门课，重复导入会被拒绝 |
| 批量添加账号 | `admin01` 在账号管理中导入[账号样例](demo/accounts-add.txt) | 新增一个学生账号和一个教师账号，重复导入会被拒绝 |
