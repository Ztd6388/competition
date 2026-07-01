#!/usr/bin/env python3
"""
MATLAB Engine 通用执行器
要求: Python 3.10-3.12（MATLAB Engine 不支持 3.13+）

用法:
    py -3.10 scripts/run_matlab.py code/q1.m                        # 单文件执行
    py -3.10 scripts/run_matlab.py code/q1.m --vars R2,MAE,beta    # 提取变量
    py -3.10 scripts/run_matlab.py code/q1.m --mat temp/result.mat # 保存 .mat
    py -3.10 scripts/run_matlab.py code/q1.m --keep-alive          # 复用会话
    py -3.10 scripts/run_matlab.py code/q1.m --export-md           # 生成论文数据表
    py -3.10 scripts/run_matlab.py --stop                          # 关闭会话

会话策略: keep-alive 会话 > 共享会话 > 新启动
首次启动 ~35s，后续秒连。
"""

import argparse
import os
import sys
import time

try:
    import matlab.engine
except ImportError:
    print("[错误] 未安装 MATLAB Engine API。请运行: pip install matlabengine")
    sys.exit(1)

SESSION_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'temp', '.matlab_engine_session')


def get_engine():
    """获取或创建 MATLAB Engine 会话"""
    # 尝试连接已有会话
    try:
        eng = matlab.engine.connect_matlab()
        print("[会话] 已连接到现有 MATLAB 会话")
        return eng
    except Exception:
        pass

    # 启动新会话
    print("[会话] 启动新 MATLAB Engine（首次约 35s）...")
    eng = matlab.engine.start_matlab('-nodesktop')
    print("[会话] MATLAB Engine 就绪")
    return eng


def run_script(eng, script_path, vars_list=None, mat_path=None, export_md=False):
    """执行 MATLAB 脚本并读取结果"""
    script_dir = os.path.dirname(os.path.abspath(script_path))
    script_name = os.path.splitext(os.path.basename(script_path))[0]

    # 切换到脚本所在目录
    original_dir = os.getcwd()
    try:
        os.chdir(script_dir)
        print(f"[执行] 运行 {script_name}.m ...")
        eng.eval(f"run('{script_name}.m')", nargout=0)
        print(f"[执行] {script_name}.m 完成")

        # 读取指定变量
        if vars_list:
            print(f"[变量] 提取: {', '.join(vars_list)}")
            for var in vars_list:
                try:
                    val = eng.eval(var)
                    print(f"  {var} = {val}")
                except Exception as e:
                    print(f"  {var}: 读取失败 ({e})")

        # 保存 .mat 文件
        if mat_path:
            mat_abs = os.path.abspath(mat_path)
            os.makedirs(os.path.dirname(mat_abs), exist_ok=True)
            print(f"[保存] 工作区 → {mat_path}")
            eng.eval(f"save('{mat_abs.replace(chr(92), '/')}')", nargout=0)

        # 导出论文数据 Markdown
        if export_md:
            export_paper_data(eng, script_dir)

    finally:
        os.chdir(original_dir)


def export_paper_data(eng, script_dir):
    """生成 thinking/论文_数据.md"""
    thinking_dir = os.path.join(script_dir, '..', 'thinking')
    os.makedirs(thinking_dir, exist_ok=True)

    try:
        who_result = eng.eval("who")
        vars_list = list(who_result) if who_result else []

        md_path = os.path.join(thinking_dir, '论文_数据.md')
        with open(md_path, 'w', encoding='utf-8') as f:
            f.write(f"# 论文数据\n\n")
            f.write(f"> 自动生成于 {time.strftime('%Y-%m-%d %H:%M:%S')}\n\n")
            f.write(f"| 变量 | 值 |\n")
            f.write(f"|------|----|\n")
            for var in vars_list:
                if var.startswith('_'):
                    continue
                try:
                    val = eng.eval(var)
                    # 处理不同类型
                    if hasattr(val, 'size'):
                        size = val.size
                        if all(s == 1 for s in size):
                            f.write(f"| {var} | {val} |\n")
                        else:
                            f.write(f"| {var} | [{'+'.join(str(s) for s in size)}] |\n")
                    else:
                        f.write(f"| {var} | {val} |\n")
                except Exception:
                    f.write(f"| {var} | (无法读取) |\n")

        print(f"[导出] 论文数据 → {md_path}")
    except Exception as e:
        print(f"[导出] 论文数据失败: {e}")


def stop_engine(eng):
    """关闭 Engine 会话"""
    try:
        eng.quit()
        print("[会话] MATLAB Engine 已关闭")
    except Exception as e:
        print(f"[会话] 关闭失败: {e}")


def main():
    parser = argparse.ArgumentParser(description="MATLAB Engine 通用执行器")
    parser.add_argument("script", nargs="?", help="要执行的 .m 文件路径")
    parser.add_argument("--vars", help="要提取的变量，逗号分隔（如 R2,MAE,beta）")
    parser.add_argument("--mat", help="保存工作区到 .mat 文件路径")
    parser.add_argument("--keep-alive", action="store_true", help="保持会话不关闭")
    parser.add_argument("--export-md", action="store_true", help="生成论文数据 Markdown")
    parser.add_argument("--stop", action="store_true", help="关闭所有 MATLAB 会话")

    args = parser.parse_args()

    # --stop 模式
    if args.stop:
        try:
            eng = matlab.engine.connect_matlab()
            eng.quit()
            print("[会话] 已关闭所有 MATLAB Engine 会话")
        except Exception:
            print("[会话] 没有运行中的 MATLAB Engine 会话")
        return

    if not args.script:
        parser.print_help()
        return

    if not os.path.exists(args.script):
        print(f"[错误] 文件不存在: {args.script}")
        sys.exit(1)

    vars_list = args.vars.split(",") if args.vars else None

    eng = get_engine()
    try:
        run_script(eng, args.script, vars_list, args.mat, args.export_md)
    finally:
        if not args.keep_alive:
            stop_engine(eng)
        else:
            print("[会话] Keep-alive 模式，会话保持运行")


if __name__ == "__main__":
    main()
