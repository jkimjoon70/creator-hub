#!/bin/bash

# Creator Hub 베타 테스트 환경 설정 스크립트

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

# 베타 테스트 로고
print_beta_logo() {
    echo -e "${PURPLE}"
    echo "  ____      _          _____         _   "
    echo " |  _ \    | |        |_   _|       | |  "
    echo " | |_) | __| |_ __ _    | | ___  ___| |_ "
    echo " |  _ < / _\` | '__| |   | |/ _ \/ __| __|"
    echo " | |_) | (_| | |  | |   | |  __/\__ \ |_ "
    echo " |____/ \__,_|_|  |_|   \_/\___||___/\__|"
    echo ""
    echo -e "${GREEN}Creator Hub 베타 테스트 환경${NC}"
    echo -e "${YELLOW}테스터 여러분을 환영합니다! 🎉${NC}"
    echo ""
}

# 베타 테스터 정보 수집
collect_beta_info() {
    echo -e "${BLUE}📝 베타 테스터 정보를 입력해주세요:${NC}"
    echo ""
    
    read -p "이름: " TESTER_NAME
    read -p "이메일: " TESTER_EMAIL
    read -p "GitHub 사용자명: " GITHUB_USERNAME
    read -p "테스트 목적 (블로그/포트폴리오/수익화): " TEST_PURPOSE
    read -p "기술 수준 (초급/중급/고급): " TECH_LEVEL
    
    echo ""
    echo -e "${GREEN}✅ 정보 수집 완료${NC}"
}

# 베타 환경 설정
setup_beta_environment() {
    echo -e "${BLUE}🔧 베타 테스트 환경 설정 중...${NC}"
    
    # 베타 브랜치 생성
    git checkout -b beta-test
    
    # 베타 설정 파일 생성
    cat > config-beta.yaml << EOF
baseURL: 'https://$GITHUB_USERNAME.github.io'
languageCode: 'ko-kr'
title: '$TESTER_NAME의 Creator Hub (베타)'
theme: 'creator-theme'

# 베타 테스트 설정
params:
  beta_mode: true
  tester_info:
    name: '$TESTER_NAME'
    email: '$TESTER_EMAIL'
    purpose: '$TEST_PURPOSE'
    tech_level: '$TECH_LEVEL'
  
  # 베타 기능 활성화
  features:
    advanced_analytics: true
    experimental_ui: true
    debug_mode: true
    feedback_widget: true
  
  # 기본 수익화 설정 (테스트용)
  monetization:
    donation:
      enabled: true
      donationbox_url: 'https://link.donationbox.co.kr/donationBoxList.jsp?campaignuid=dVW3P76gM3'
    
    # 테스트용 결제 시스템
    payments:
      test_mode: true
      paypal_sandbox: true
EOF

    echo -e "${GREEN}✅ 베타 환경 설정 완료${NC}"
}

# 베타 테스트 도구 설치
install_beta_tools() {
    echo -e "${BLUE}🛠 베타 테스트 도구 설치 중...${NC}"
    
    # 피드백 위젯 생성
    mkdir -p layouts/partials/beta
    
    cat > layouts/partials/beta/feedback-widget.html << 'EOF'
<!-- 베타 테스트 피드백 위젯 -->
{{ if .Site.Params.beta_mode }}
<div id="beta-feedback-widget" class="fixed bottom-4 left-4 z-50">
    <button id="feedback-toggle" 
            class="bg-orange-500 text-white p-3 rounded-full shadow-lg hover:bg-orange-600 transition-all duration-200">
        <i class="fas fa-comment-alt"></i>
    </button>
    
    <div id="feedback-panel" 
         class="hidden absolute bottom-16 left-0 bg-white rounded-lg shadow-xl p-4 w-80 border border-gray-200">
        <h3 class="font-bold text-gray-900 mb-3">베타 테스트 피드백</h3>
        
        <form id="feedback-form" onsubmit="submitFeedback(event)">
            <div class="mb-3">
                <label class="block text-sm font-medium text-gray-700 mb-1">피드백 유형</label>
                <select name="type" class="w-full border border-gray-300 rounded px-3 py-2" required>
                    <option value="">선택하세요</option>
                    <option value="bug">버그 신고</option>
                    <option value="feature">기능 제안</option>
                    <option value="ui">UI/UX 개선</option>
                    <option value="performance">성능 이슈</option>
                    <option value="other">기타</option>
                </select>
            </div>
            
            <div class="mb-3">
                <label class="block text-sm font-medium text-gray-700 mb-1">상세 내용</label>
                <textarea name="content" 
                          class="w-full border border-gray-300 rounded px-3 py-2 h-20" 
                          placeholder="자세한 내용을 입력해주세요..." 
                          required></textarea>
            </div>
            
            <div class="mb-3">
                <label class="block text-sm font-medium text-gray-700 mb-1">우선순위</label>
                <select name="priority" class="w-full border border-gray-300 rounded px-3 py-2">
                    <option value="low">낮음</option>
                    <option value="medium" selected>보통</option>
                    <option value="high">높음</option>
                    <option value="critical">긴급</option>
                </select>
            </div>
            
            <div class="flex space-x-2">
                <button type="submit" 
                        class="flex-1 bg-blue-600 text-white py-2 rounded hover:bg-blue-700 transition-colors">
                    전송
                </button>
                <button type="button" 
                        onclick="closeFeedbackPanel()" 
                        class="px-4 py-2 border border-gray-300 rounded hover:bg-gray-50 transition-colors">
                    닫기
                </button>
            </div>
        </form>
    </div>
</div>

<script>
document.getElementById('feedback-toggle').addEventListener('click', function() {
    const panel = document.getElementById('feedback-panel');
    panel.classList.toggle('hidden');
});

function closeFeedbackPanel() {
    document.getElementById('feedback-panel').classList.add('hidden');
}

function submitFeedback(event) {
    event.preventDefault();
    
    const formData = new FormData(event.target);
    const feedback = {
        type: formData.get('type'),
        content: formData.get('content'),
        priority: formData.get('priority'),
        url: window.location.href,
        timestamp: new Date().toISOString(),
        tester: '{{ .Site.Params.tester_info.name }}',
        email: '{{ .Site.Params.tester_info.email }}'
    };
    
    // GitHub Issues API로 피드백 전송
    fetch('https://api.github.com/repos/creator-hub/feedback/issues', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            title: `[베타] ${feedback.type}: ${feedback.content.substring(0, 50)}...`,
            body: `
**피드백 유형**: ${feedback.type}
**우선순위**: ${feedback.priority}
**테스터**: ${feedback.tester} (${feedback.email})
**URL**: ${feedback.url}
**시간**: ${feedback.timestamp}

**상세 내용**:
${feedback.content}
            `,
            labels: ['beta-feedback', feedback.type, feedback.priority]
        })
    })
    .then(response => {
        if (response.ok) {
            alert('피드백이 성공적으로 전송되었습니다. 감사합니다!');
            event.target.reset();
            closeFeedbackPanel();
        } else {
            alert('피드백 전송에 실패했습니다. 다시 시도해주세요.');
        }
    })
    .catch(error => {
        console.error('Feedback submission error:', error);
        alert('피드백 전송 중 오류가 발생했습니다.');
    });
}
</script>
{{ end }}
EOF

    # 베타 테스트 대시보드 생성
    mkdir -p content/beta
    cat > content/beta/_index.md << EOF
---
title: "베타 테스트 대시보드"
date: $(date -u +"%Y-%m-%dT%H:%M:%SZ")
draft: false
layout: "beta-dashboard"
---

# 베타 테스트 대시보드

안녕하세요, **$TESTER_NAME**님! Creator Hub 베타 테스트에 참여해주셔서 감사합니다.

## 🎯 테스트 목표

- **주요 목적**: $TEST_PURPOSE
- **기술 수준**: $TECH_LEVEL
- **테스트 기간**: 2주

## 📋 테스트 체크리스트

### 기본 기능 테스트
- [ ] 사이트 설치 및 배포
- [ ] 블로그 포스트 작성
- [ ] 포트폴리오 작품 추가
- [ ] 메뉴 및 네비게이션 테스트
- [ ] 반응형 디자인 확인

### 수익화 기능 테스트
- [ ] 후원 버튼 동작 확인
- [ ] 디지털 상품 페이지 생성
- [ ] 서비스 예약 시스템 테스트
- [ ] 뉴스레터 구독 기능

### 고급 기능 테스트
- [ ] SEO 최적화 확인
- [ ] 성능 테스트
- [ ] 소셜 미디어 연동
- [ ] 분석 도구 연동

## 🐛 알려진 이슈

현재 베타 버전에서 알려진 이슈들입니다:

1. **이미지 최적화**: 일부 이미지가 느리게 로드될 수 있습니다.
2. **모바일 메뉴**: 특정 브라우저에서 메뉴가 제대로 표시되지 않을 수 있습니다.
3. **검색 기능**: 한글 검색 시 일부 결과가 누락될 수 있습니다.

## 📞 지원

문제가 발생하거나 질문이 있으시면:

- **피드백 위젯**: 화면 왼쪽 하단의 피드백 버튼 클릭
- **이메일**: beta@creator-hub.io
- **Discord**: #beta-testing 채널

## 🎁 베타 테스터 혜택

베타 테스트 완료 시 다음 혜택을 제공합니다:

- **프리미엄 템플릿** 무료 제공
- **1:1 설정 지원** 서비스
- **베타 테스터 배지** 및 인증서
- **정식 출시 시 우선 지원**
EOF

    echo -e "${GREEN}✅ 베타 테스트 도구 설치 완료${NC}"
}

# 베타 테스트 가이드 생성
create_beta_guide() {
    echo -e "${BLUE}📚 베타 테스트 가이드 생성 중...${NC}"
    
    cat > BETA-TESTING-GUIDE.md << EOF
# 🧪 Creator Hub 베타 테스트 가이드

## 환영합니다!

Creator Hub 베타 테스트에 참여해주셔서 감사합니다. 이 가이드는 효과적인 테스트를 위한 지침을 제공합니다.

## 🎯 테스트 목표

1. **기능 검증**: 모든 핵심 기능이 정상 작동하는지 확인
2. **사용성 평가**: 사용자 경험의 편의성과 직관성 평가
3. **성능 측정**: 로딩 속도 및 반응성 테스트
4. **버그 발견**: 예상치 못한 오류나 문제점 발견

## 📋 테스트 시나리오

### 시나리오 1: 첫 사용자 경험
1. 설치 스크립트 실행
2. 기본 설정 완료
3. 첫 번째 블로그 포스트 작성
4. 사이트 미리보기 확인

**예상 소요 시간**: 10-15분
**성공 기준**: 오류 없이 사이트가 생성되고 접근 가능

### 시나리오 2: 콘텐츠 관리
1. 여러 개의 블로그 포스트 작성
2. 포트폴리오 작품 3개 이상 추가
3. 이미지 업로드 및 최적화 테스트
4. 카테고리 및 태그 설정

**예상 소요 시간**: 30-45분
**성공 기준**: 모든 콘텐츠가 정상적으로 표시됨

### 시나리오 3: 수익화 설정
1. 후원 시스템 연동
2. 디지털 상품 페이지 생성
3. 서비스 예약 시스템 설정
4. 결제 테스트 (테스트 모드)

**예상 소요 시간**: 20-30분
**성공 기준**: 모든 수익화 도구가 정상 작동

### 시나리오 4: 커스터마이징
1. 색상 테마 변경
2. 메뉴 구조 수정
3. 레이아웃 조정
4. 커스텀 CSS 적용

**예상 소요 시간**: 15-25분
**성공 기준**: 변경사항이 정확히 반영됨

## 🐛 버그 리포팅 가이드

### 버그 발견 시 기록할 정보
1. **재현 단계**: 버그가 발생한 정확한 단계
2. **예상 결과**: 정상적으로 작동했을 때의 예상 결과
3. **실제 결과**: 실제로 발생한 문제
4. **환경 정보**: 브라우저, 운영체제, 디바이스
5. **스크린샷**: 가능한 경우 화면 캡처

### 버그 우선순위
- **Critical**: 사이트가 전혀 작동하지 않음
- **High**: 주요 기능이 작동하지 않음
- **Medium**: 일부 기능에 문제가 있음
- **Low**: 사소한 UI/UX 문제

## 📊 성능 테스트

### 측정 항목
1. **페이지 로딩 시간**: 3초 이내 목표
2. **이미지 로딩**: 지연 로딩 정상 작동
3. **모바일 성능**: 모든 디바이스에서 원활한 작동
4. **SEO 점수**: Google PageSpeed Insights 90점 이상

### 테스트 도구
- **Google PageSpeed Insights**: 성능 및 SEO 점수
- **GTmetrix**: 상세한 성능 분석
- **Mobile-Friendly Test**: 모바일 호환성
- **브라우저 개발자 도구**: 네트워크 및 성능 분석

## 💬 피드백 제공 방법

### 1. 피드백 위젯 사용
- 화면 왼쪽 하단의 피드백 버튼 클릭
- 피드백 유형 선택 및 상세 내용 작성

### 2. 이메일 피드백
- **주소**: beta@creator-hub.io
- **제목**: [베타 피드백] 간단한 요약
- **내용**: 상세한 피드백 및 제안사항

### 3. GitHub Issues
- 기술적인 버그나 개선사항은 GitHub Issues 활용
- 라벨을 적절히 사용하여 분류

## 🎁 베타 테스터 혜택

### 즉시 혜택
- **베타 테스터 전용 Discord 채널** 접근
- **개발팀과 직접 소통** 기회
- **새로운 기능 우선 체험**

### 테스트 완료 후 혜택
- **프리미엄 템플릿 패키지** (가치 $99)
- **1:1 개인 설정 지원** (가치 $50)
- **베타 테스터 인증서** 및 배지
- **정식 출시 시 평생 무료 지원**

## 📅 테스트 일정

### 1주차: 기본 기능 테스트
- 설치 및 초기 설정
- 기본 콘텐츠 작성
- 주요 기능 동작 확인

### 2주차: 고급 기능 및 최적화
- 수익화 도구 테스트
- 성능 최적화 확인
- 커스터마이징 테스트

### 3주차: 피드백 정리 및 개선
- 발견된 이슈 정리
- 개선사항 제안
- 최종 피드백 제출

## 🤝 커뮤니티

### Discord 채널
- **#beta-general**: 일반적인 토론
- **#beta-bugs**: 버그 신고 및 토론
- **#beta-features**: 새로운 기능 제안
- **#beta-help**: 도움 요청

### 정기 미팅
- **매주 금요일 오후 8시**: 베타 테스터 화상 미팅
- **월 2회**: 개발팀과의 피드백 세션

## 📞 긴급 지원

심각한 문제나 긴급한 도움이 필요한 경우:

- **Discord**: @beta-support 멘션
- **이메일**: urgent@creator-hub.io
- **전화**: 070-1234-5678 (평일 9-18시)

---

**다시 한 번 베타 테스트에 참여해주셔서 감사합니다!**
**여러분의 소중한 피드백으로 Creator Hub가 더욱 완벽해질 수 있습니다.** 🚀
EOF

    echo -e "${GREEN}✅ 베타 테스트 가이드 생성 완료${NC}"
}

# 베타 테스트 완료 메시지
show_beta_completion() {
    echo ""
    echo -e "${GREEN}🎉 베타 테스트 환경 설정 완료! 🎉${NC}"
    echo ""
    echo -e "${BLUE}📍 베타 테스터 정보:${NC}"
    echo -e "   👤 이름: $TESTER_NAME"
    echo -e "   📧 이메일: $TESTER_EMAIL"
    echo -e "   🎯 목적: $TEST_PURPOSE"
    echo -e "   📊 수준: $TECH_LEVEL"
    echo ""
    echo -e "${PURPLE}🔗 베타 테스트 리소스:${NC}"
    echo -e "   📚 가이드: ./BETA-TESTING-GUIDE.md"
    echo -e "   🎛 대시보드: /beta/"
    echo -e "   💬 피드백: 화면 왼쪽 하단 위젯"
    echo -e "   📞 지원: beta@creator-hub.io"
    echo ""
    echo -e "${YELLOW}⏰ 다음 단계:${NC}"
    echo -e "   1. BETA-TESTING-GUIDE.md 파일을 읽어보세요"
    echo -e "   2. 베타 테스트 시나리오를 따라 테스트하세요"
    echo -e "   3. 발견한 문제나 개선사항을 피드백해주세요"
    echo -e "   4. Discord #beta-testing 채널에 참여하세요"
    echo ""
    echo -e "${GREEN}✨ 함께 만들어가는 Creator Hub! ✨${NC}"
}

# 메인 함수
main() {
    print_beta_logo
    
    echo -e "${BLUE}Creator Hub 베타 테스트 환경을 설정합니다...${NC}"
    echo ""
    
    collect_beta_info
    setup_beta_environment
    install_beta_tools
    create_beta_guide
    
    show_beta_completion
}

# 스크립트 실행
main "$@"