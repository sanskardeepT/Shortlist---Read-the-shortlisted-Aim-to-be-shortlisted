export interface Env {
  DB: D1Database;
  GEMINI_API_KEY: string;
  ADMIN_PASSWORD: string;
  FCM_SERVICE_ACCOUNT_JSON?: string;
}

export type LanguageCode = 'en' | 'hi' | 'mr';
export type ExamTarget = 'UPSC' | 'MPSC' | 'both';
export type ExamPaper = 'Prelims' | 'GS1' | 'GS2' | 'GS3' | 'GS4' | 'Essay' | 'Interview';
export type PriorityLevel = 'must-read' | 'skim' | 'skip';
export type ItemStatus = 'draft' | 'approved' | 'rejected';

export interface RecallQuestion {
  q: string;
  a: string;
}

export interface InterviewQuestion {
  q: string;
  points: string[];
}

export interface LocalizedContent {
  title: string;
  summary: string;
  why_it_matters: string;
  recall_questions: RecallQuestion[];
  interview_questions: InterviewQuestion[];
}

export interface EnrichedNewsPayload {
  exam: ExamTarget;
  subject: string;
  paper: ExamPaper;
  question_type: string;
  maharashtra_flag: boolean;
  priority: PriorityLevel;
  en: LocalizedContent;
  hi: LocalizedContent;
  mr: LocalizedContent;
}

export interface RawNewsItem {
  source_id: string;
  source_url: string;
  source_title: string;
  published_at: string;
  raw_excerpt: string;
}

export type SourceFlags = Record<string, boolean>;
