#!/usr/bin/env python3
"""
Generate Korean metadata for existing WAV files
"""

import json
import os
from pathlib import Path

def generate_korean_metadata(wavs_dir, output_file):
    korean_phrases = [
        "안녕하세요.",  # Hello
        "감사합니다.",  # Thank you
        "죄송합니다.",  # I'm sorry
        "안녕히 가세요.",  # Goodbye
        "좋은 아침입니다.",  # Good morning
        "좋은 저녁입니다.",  # Good evening
        "어떻게 지내세요?",  # How are you?
        "만나서 반갑습니다.",  # Nice to meet you
        "또 만나요.",  # See you again
        "잘 지내세요.",  # Take care
        "오늘 날씨가 좋네요.",  # The weather is nice today
        "시간이 있으시면 커피 마시러 가요.",  # If you have time, let's go for coffee
        "한국어를 배우고 있어요.",  # I'm learning Korean
        "서울에 살고 있습니다.",  # I live in Seoul
        "학교에 다니고 있어요.",  # I'm going to school
        "일이 많아서 바쁩니다.",  # I'm busy with a lot of work
        "가족과 함께 여행을 갔어요.",  # I went on a trip with my family
        "음식이 정말 맛있어요.",  # The food is really delicious
        "영화 보러 갈까요?",  # Shall we go watch a movie?
        "책을 읽는 것을 좋아해요.",  # I like reading books
        "음악을 듣고 있어요.",  # I'm listening to music
        "운동을 하러 갔어요.",  # I went to exercise
        "친구들과 만날 예정이에요.",  # I'm planning to meet friends
        "쇼핑을 하러 갔어요.",  # I went shopping
        "공원에서 산책했어요.",  # I took a walk in the park
        "집에서 쉬고 있어요.",  # I'm resting at home
        "한국 드라마를 보고 있어요.",  # I'm watching Korean dramas
        "요리를 배우고 싶어요.",  # I want to learn cooking
        "새로운 친구를 만났어요.",  # I met a new friend
        "내일 회의가 있어요.",  # I have a meeting tomorrow
        "주말에 뭐 하세요?",  # What do you do on weekends?
        "비가 많이 오네요.",  # It's raining a lot
        "지하철을 타고 갑니다.",  # I'm taking the subway
        "한국 음식을 좋아해요.",  # I like Korean food
        "시간이 빨리 지나가네요.",  # Time passes quickly
        "새해 복 많이 받으세요.",  # Happy New Year
        "생일 축하합니다.",  # Happy birthday
        "건강하세요.",  # Stay healthy
        "열심히 공부하세요.",  # Study hard
        "맛있게 드세요.",  # Enjoy your meal
        "안전하게 가세요.",  # Go safely
        "좋은 하루 되세요.",  # Have a good day
        "편안한 밤 되세요.",  # Have a comfortable night
        "꿈 좋은 꿈 꾸세요.",  # Sweet dreams
        "행복하세요.",  # Be happy
        "성공하세요.",  # Be successful
        "즐거운 시간 보내세요.",  # Have a good time
        "조심히 가세요.",  # Go carefully
        "다음에 또 만나요.",  # See you next time
        "언제나 응원할게요."  # I'll always support you
    ]
    
    # Get all WAV files
    wav_files = sorted([f for f in os.listdir(wavs_dir) if f.endswith('.wav')])
    
    metadata = []
    for i, wav_file in enumerate(wav_files):
        if i < len(korean_phrases):
            korean_text = korean_phrases[i]
        else:
            korean_text = f"한국어 문장 {i+1}번입니다."
        
        metadata.append({
            "filename": wav_file,
            "korean_text": korean_text,
            "file_index": i + 1
        })
    
    # Save metadata
    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(metadata, f, indent=2, ensure_ascii=False)
    
    print(f"Generated metadata for {len(metadata)} files")
    print(f"Saved to: {output_file}")

if __name__ == "__main__":
    wavs_dir = "/home/hsyyu/repo/TextyMcSpeechy/datasets/speaker_001_yourname/wavs"
    output_file = "/home/hsyyu/repo/TextyMcSpeechy/datasets/speaker_001_yourname/korean_metadata.json"
    generate_korean_metadata(wavs_dir, output_file)
