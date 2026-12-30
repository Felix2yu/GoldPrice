# GoldPrice —— 目标约定见 Felix2yu/.github/docs/makefile.md
# AppKit 菜单栏应用（swiftc 直接编译成 .app）；无 Dockerfile，docker 按 NO_DOCKER 豁免。
APP := GoldPrice.app

.PHONY: help build dev test lint lint-strict fmt clean

help:
	@echo "make build       ./build.sh 编译并打包 $(APP)"
	@echo "make dev         构建后打开 $(APP)"
	@echo "make test        校验 .app 产物结构（本仓暂无单元测试）"
	@echo "make lint        编译期类型检查（./build.sh）"
	@echo "make lint-strict 追加 xcrun swift-format lint --strict（存量告警未清零）"
	@echo "make fmt         xcrun swift-format format -i 写回"
	@echo "make clean       删除 $(APP) 与 .build"

build:
	./build.sh

dev: build
	open "$(APP)"

test: build
	@test -x "$(APP)/Contents/MacOS/GoldPrice" || { echo "缺少可执行文件"; exit 1; }
	@test -f "$(APP)/Contents/Info.plist" || { echo "缺少 Info.plist"; exit 1; }
	@echo "产物校验通过（本仓暂无单元测试）"

lint: build

lint-strict: lint
	xcrun swift-format lint -r --strict Sources

fmt:
	xcrun swift-format format -i -r Sources

clean:
	rm -rf "$(APP)" .build
