#!/bin/bash

# Creator Hub 원클릭 설치 스크립트
# GitHub 기반 1인 창작자 통합솔루션

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# 로고 출력
print_logo() {
    echo -e "${BLUE}"
    echo "  ____                _             _   _       _     "
    echo " / ___|_ __ ___  __ _| |_ ___  _ __| | | |_   _| |__  "
    echo "| |   | '__/ _ \/ _\` | __/ _ \| '__| |_| | | | | '_ \ "
    echo "| |___| | |  __/ (_| | || (_) | |  |  _  | |_| | |_) |"
    echo " \____|_|  \___|\__,_|\__\___/|_|  |_| |_|\__,_|_.__/ "
    echo ""
    echo -e "${PURPLE}1인 창작자를 위한 완전 무료 통합솔루션${NC}"
    echo -e "${GREEN}GitHub 기반 지출 0원 솔루션${NC}"
    echo ""
}

# 진행 상황 표시
show_progress() {
    local current=$1
    local total=$2
    local message=$3
    local percent=$((current * 100 / total))
    
    echo -e "${BLUE}[${current}/${total}] ${message}... (${percent}%)${NC}"
}

# 에러 처리
handle_error() {
    echo -e "${RED}❌ 오류가 발생했습니다: $1${NC}"
    echo -e "${YELLOW}💡 해결 방법을 확인하려면 https://creator-hub.github.io/docs/troubleshooting 을 방문하세요${NC}"
    exit 1
}

# 성공 메시지
show_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

# 경고 메시지
show_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# 정보 메시지
show_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# 사용자 입력 받기
get_user_input() {
    local prompt=$1
    local default=$2
    local var_name=$3
    
    if [ -n "$default" ]; then
        read -p "$prompt [$default]: " input
        input=${input:-$default}
    else
        read -p "$prompt: " input
    fi
    
    eval "$var_name='$input'"
}

# GitHub CLI 설치 확인
check_github_cli() {
    if ! command -v gh &> /dev/null; then
        show_warning "GitHub CLI가 설치되어 있지 않습니다."
        echo -e "${BLUE}GitHub CLI 설치 방법:${NC}"
        echo "macOS: brew install gh"
        echo "Ubuntu: sudo apt install gh"
        echo "Windows: winget install GitHub.cli"
        echo ""
        read -p "GitHub CLI를 설치한 후 Enter를 눌러주세요..."
        
        if ! command -v gh &> /dev/null; then
            handle_error "GitHub CLI가 여전히 설치되어 있지 않습니다."
        fi
    fi
}

# GitHub 인증 확인
check_github_auth() {
    if ! gh auth status &> /dev/null; then
        show_warning "GitHub에 로그인되어 있지 않습니다."
        echo -e "${BLUE}GitHub 로그인을 진행합니다...${NC}"
        gh auth login
    fi
    
    show_success "GitHub 인증 완료"
}

# 저장소 생성
create_repository() {
    local repo_name=$1
    local description=$2
    
    show_info "GitHub 저장소 생성 중: $repo_name"
    
    if gh repo create "$repo_name" --public --description "$description" --clone; then
        show_success "저장소 생성 완료: $repo_name"
        cd "$repo_name"
    else
        handle_error "저장소 생성에 실패했습니다."
    fi
}

# Hugo 설치 확인
check_hugo() {
    if ! command -v hugo &> /dev/null; then
        show_warning "Hugo가 설치되어 있지 않습니다."
        echo -e "${BLUE}Hugo 설치 중...${NC}"
        
        # OS별 Hugo 설치
        if [[ "$OSTYPE" == "darwin"* ]]; then
            # macOS
            if command -v brew &> /dev/null; then
                brew install hugo
            else
                handle_error "Homebrew가 설치되어 있지 않습니다. https://brew.sh 에서 설치하세요."
            fi
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            # Linux
            if command -v apt &> /dev/null; then
                sudo apt update && sudo apt install hugo
            elif command -v yum &> /dev/null; then
                sudo yum install hugo
            else
                handle_error "패키지 매니저를 찾을 수 없습니다. Hugo를 수동으로 설치하세요."
            fi
        else
            handle_error "지원되지 않는 운영체제입니다. Hugo를 수동으로 설치하세요."
        fi
    fi
    
    show_success "Hugo 설치 확인 완료"
}

# 템플릿 다운로드
download_template() {
    local template_name=$1
    
    show_info "템플릿 다운로드 중: $template_name"
    
    # Creator Hub 템플릿 저장소에서 다운로드
    curl -L "https://github.com/creator-hub/templates/archive/refs/heads/$template_name.zip" -o template.zip
    
    if [ -f template.zip ]; then
        unzip -q template.zip
        cp -r "templates-$template_name"/* .
        rm -rf template.zip "templates-$template_name"
        show_success "템플릿 다운로드 완료"
    else
        handle_error "템플릿 다운로드에 실패했습니다."
    fi
}

# 설정 파일 생성
create_config() {
    local site_title=$1
    local site_description=$2
    local author_name=$3
    local github_username=$4
    
    show_info "설정 파일 생성 중..."
    
    cat > config.yaml << EOF
baseURL: 'https://$github_username.github.io'
languageCode: 'ko-kr'
title: '$site_title'
theme: 'creator-theme'

defaultContentLanguage: 'ko'
enableRobotsTXT: true
enableGitInfo: true
enableEmoji: true

params:
  description: '$site_description'
  author: '$author_name'
  
  social:
    github: 'https://github.com/$github_username'
  
  monetization:
    donation:
      enabled: true
      donationbox_url: 'https://link.donationbox.co.kr/donationBoxList.jsp?campaignuid=dVW3P76gM3'
  
  analytics:
    google_analytics: ''
  
  comments:
    enabled: true

markup:
  goldmark:
    renderer:
      unsafe: true
  highlight:
    style: github
    lineNos: true

outputs:
  home: ["HTML", "RSS", "JSON"]
EOF

    show_success "설정 파일 생성 완료"
}

# GitHub Actions 워크플로우 생성
create_github_actions() {
    show_info "GitHub Actions 워크플로우 생성 중..."
    
    mkdir -p .github/workflows
    
    cat > .github/workflows/deploy.yml << 'EOF'
name: Deploy Hugo Site

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout
      uses: actions/checkout@v3
      with:
        submodules: true
        fetch-depth: 0
    
    - name: Setup Hugo
      uses: peaceiris/actions-hugo@v2
      with:
        hugo-version: 'latest'
        extended: true
    
    - name: Build
      run: hugo --minify
    
    - name: Deploy
      uses: peaceiris/actions-gh-pages@v3
      if: github.ref == 'refs/heads/main'
      with:
        github_token: ${{ secrets.GITHUB_TOKEN }}
        publish_dir: ./public
        cname: ${{ github.repository_owner }}.github.io
EOF

    show_success "GitHub Actions 워크플로우 생성 완료"
}

# 샘플 콘텐츠 생성
create_sample_content() {
    show_info "샘플 콘텐츠 생성 중..."
    
    mkdir -p content/blog content/portfolio content/about
    
    # 첫 번째 블로그 포스트
    cat > content/blog/welcome.md << 'EOF'
---
title: "Creator Hub에 오신 것을 환영합니다!"
date: 2024-01-01T00:00:00+09:00
draft: false
tags: ["환영", "시작하기"]
categories: ["공지사항"]
description: "Creator Hub로 시작하는 1인 창작자의 새로운 여정"
---

# Creator Hub에 오신 것을 환영합니다! 🎉

안녕하세요! Creator Hub를 선택해주셔서 감사합니다.

## 🚀 무엇을 할 수 있나요?

- **블로그 운영**: SEO 최적화된 고성능 블로그
- **포트폴리오 관리**: 전문적인 작품 전시
- **수익화**: 다양한 수익 창출 도구
- **커뮤니티**: 다른 창작자들과의 네트워킹

## 💡 다음 단계

1. 프로필 정보를 업데이트하세요
2. 첫 번째 작품을 포트폴리오에 추가하세요
3. 수익화 도구를 설정하세요

함께 멋진 창작 여정을 시작해봅시다! ✨
EOF

    # About 페이지
    cat > content/about/_index.md << 'EOF'
---
title: "소개"
date: 2024-01-01T00:00:00+09:00
draft: false
---

# 안녕하세요! 👋

저는 Creator Hub를 사용하는 1인 창작자입니다.

## 🎯 저의 미션

창작을 통해 세상에 긍정적인 영향을 미치고 싶습니다.

## 🛠 사용하는 도구들

- **Creator Hub**: 블로그 및 포트폴리오 관리
- **GitHub**: 버전 관리 및 협업
- **기타 창작 도구들**

## 📞 연락하기

궁금한 점이 있으시면 언제든 연락주세요!
EOF

    show_success "샘플 콘텐츠 생성 완료"
}

# GitHub Pages 설정
setup_github_pages() {
    show_info "GitHub Pages 설정 중..."
    
    # GitHub Pages 활성화
    gh api repos/:owner/:repo --method PATCH --field "has_pages=true"
    gh api repos/:owner/:repo/pages --method POST --field "source[branch]=gh-pages" --field "source[path]=/"
    
    show_success "GitHub Pages 설정 완료"
}

# 초기 커밋 및 푸시
initial_commit() {
    show_info "초기 커밋 및 푸시 중..."
    
    git add .
    git commit -m "🎉 Initial commit: Creator Hub setup complete"
    git push origin main
    
    show_success "초기 커밋 완료"
}

# 설치 완료 메시지
show_completion() {
    local github_username=$1
    local repo_name=$2
    
    echo ""
    echo -e "${GREEN}🎉 축하합니다! Creator Hub 설치가 완료되었습니다! 🎉${NC}"
    echo ""
    echo -e "${BLUE}📍 사이트 정보:${NC}"
    echo -e "   🌐 사이트 URL: https://$github_username.github.io"
    echo -e "   📁 GitHub 저장소: https://github.com/$github_username/$repo_name"
    echo ""
    echo -e "${YELLOW}⏰ 배포 시간: 약 5-10분 소요${NC}"
    echo -e "${BLUE}   GitHub Actions에서 자동으로 사이트를 빌드하고 배포합니다.${NC}"
    echo ""
    echo -e "${PURPLE}🔗 유용한 링크:${NC}"
    echo -e "   📚 사용 가이드: https://creator-hub.github.io/docs"
    echo -e "   💬 커뮤니티: https://github.com/creator-hub/community"
    echo -e "   🐛 이슈 리포트: https://github.com/creator-hub/creator-hub/issues"
    echo ""
    echo -e "${GREEN}✨ 창작 여정을 시작하세요! ✨${NC}"
}

# 메인 설치 함수
main() {
    print_logo
    
    echo -e "${BLUE}Creator Hub 설치를 시작합니다...${NC}"
    echo ""
    
    # 사용자 정보 수집
    echo -e "${PURPLE}📝 기본 정보를 입력해주세요:${NC}"
    get_user_input "사이트 제목" "나의 창작 허브" SITE_TITLE
    get_user_input "사이트 설명" "1인 창작자의 블로그 및 포트폴리오" SITE_DESCRIPTION
    get_user_input "작성자 이름" "" AUTHOR_NAME
    get_user_input "GitHub 사용자명" "" GITHUB_USERNAME
    get_user_input "저장소 이름" "creator-hub" REPO_NAME
    
    echo ""
    echo -e "${BLUE}템플릿을 선택해주세요:${NC}"
    echo "1) 미니멀 블로거 (깔끔한 블로그 중심)"
    echo "2) 크리에이티브 포트폴리오 (작품 전시 중심)"
    echo "3) 비즈니스 프로페셔널 (서비스 판매 중심)"
    get_user_input "템플릿 번호 (1-3)" "1" TEMPLATE_CHOICE
    
    case $TEMPLATE_CHOICE in
        1) TEMPLATE_NAME="minimal-blogger" ;;
        2) TEMPLATE_NAME="creative-portfolio" ;;
        3) TEMPLATE_NAME="business-professional" ;;
        *) TEMPLATE_NAME="minimal-blogger" ;;
    esac
    
    echo ""
    echo -e "${BLUE}설치를 시작합니다...${NC}"
    echo ""
    
    # 설치 단계 실행
    show_progress 1 8 "GitHub CLI 확인"
    check_github_cli
    
    show_progress 2 8 "GitHub 인증 확인"
    check_github_auth
    
    show_progress 3 8 "Hugo 설치 확인"
    check_hugo
    
    show_progress 4 8 "GitHub 저장소 생성"
    create_repository "$REPO_NAME" "$SITE_DESCRIPTION"
    
    show_progress 5 8 "템플릿 다운로드"
    download_template "$TEMPLATE_NAME"
    
    show_progress 6 8 "설정 파일 생성"
    create_config "$SITE_TITLE" "$SITE_DESCRIPTION" "$AUTHOR_NAME" "$GITHUB_USERNAME"
    
    show_progress 7 8 "GitHub Actions 설정"
    create_github_actions
    create_sample_content
    setup_github_pages
    
    show_progress 8 8 "초기 배포"
    initial_commit
    
    # 완료 메시지
    show_completion "$GITHUB_USERNAME" "$REPO_NAME"
}

# 스크립트 실행
main "$@"