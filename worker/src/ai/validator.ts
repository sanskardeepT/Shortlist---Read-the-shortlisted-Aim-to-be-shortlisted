import type {
  EnrichedNewsPayload,
  ExamPaper,
  ExamTarget,
  LocalizedContent,
  PriorityLevel,
} from '../types.ts';

const VALID_EXAMS = new Set<ExamTarget>(['UPSC', 'MPSC', 'both']);
const VALID_PAPERS = new Set<ExamPaper>([
  'Prelims',
  'GS1',
  'GS2',
  'GS3',
  'GS4',
  'Essay',
  'Interview',
]);
const VALID_PRIORITIES = new Set<PriorityLevel>(['must-read', 'skim', 'skip']);
export const MAX_SUMMARY_PLUS_WHY_CHARS = 500;

export type ValidationResult =
  | { ok: true; data: EnrichedNewsPayload }
  | { ok: false; errors: string[] };

function isNonEmptyString(val: unknown): val is string {
  return typeof val === 'string' && val.trim().length > 0;
}

function validateLocalized(
  lang: string,
  val: unknown,
  errors: string[],
): val is LocalizedContent {
  if (!val || typeof val !== 'object') {
    errors.push(`${lang}: must be an object`);
    return false;
  }
  const obj = val as Record<string, unknown>;

  if (!isNonEmptyString(obj.title)) errors.push(`${lang}.title: required`);
  if (!isNonEmptyString(obj.summary)) errors.push(`${lang}.summary: required`);
  if (!isNonEmptyString(obj.why_it_matters)) {
    errors.push(`${lang}.why_it_matters: required`);
  }

  if (typeof obj.summary === 'string' && typeof obj.why_it_matters === 'string') {
    const combinedLen = obj.summary.trim().length + obj.why_it_matters.trim().length;
    if (combinedLen > MAX_SUMMARY_PLUS_WHY_CHARS) {
      errors.push(
        `${lang}: summary + why_it_matters is ${combinedLen} chars (max ${MAX_SUMMARY_PLUS_WHY_CHARS})`,
      );
    }
  }

  if (!Array.isArray(obj.recall_questions) || obj.recall_questions.length !== 3) {
    errors.push(`${lang}.recall_questions: must have exactly 3 items`);
  } else {
    obj.recall_questions.forEach((rq, idx) => {
      if (
        !rq ||
        typeof rq !== 'object' ||
        !isNonEmptyString((rq as Record<string, unknown>).q) ||
        !isNonEmptyString((rq as Record<string, unknown>).a)
      ) {
        errors.push(`${lang}.recall_questions[${idx}]: must have non-empty q and a`);
      }
    });
  }

  if (!Array.isArray(obj.interview_questions) || obj.interview_questions.length !== 4) {
    errors.push(`${lang}.interview_questions: must have exactly 4 items`);
  } else {
    obj.interview_questions.forEach((iq, idx) => {
      const rec = iq as Record<string, unknown> | null;
      if (
        !rec ||
        typeof rec !== 'object' ||
        !isNonEmptyString(rec.q) ||
        !Array.isArray(rec.points) ||
        rec.points.length === 0 ||
        !rec.points.every(isNonEmptyString)
      ) {
        errors.push(
          `${lang}.interview_questions[${idx}]: must have non-empty q and points[]`,
        );
      }
    });
  }

  return errors.length === 0;
}

export function validateEnrichedPayload(raw: unknown): ValidationResult {
  const errors: string[] = [];
  if (!raw || typeof raw !== 'object') {
    return { ok: false, errors: ['Payload must be a JSON object'] };
  }

  const obj = raw as Record<string, unknown>;

  if (!VALID_EXAMS.has(obj.exam as ExamTarget)) {
    errors.push('exam: must be UPSC, MPSC, or both');
  }
  if (!isNonEmptyString(obj.subject)) {
    errors.push('subject: required');
  }
  if (!VALID_PAPERS.has(obj.paper as ExamPaper)) {
    errors.push('paper: must be Prelims, GS1, GS2, GS3, GS4, Essay, or Interview');
  }
  if (!isNonEmptyString(obj.question_type)) {
    errors.push('question_type: required');
  }
  if (typeof obj.maharashtra_flag !== 'boolean') {
    errors.push('maharashtra_flag: must be boolean');
  }
  if (!VALID_PRIORITIES.has(obj.priority as PriorityLevel)) {
    errors.push('priority: must be must-read, skim, or skip');
  }

  validateLocalized('en', obj.en, errors);
  validateLocalized('hi', obj.hi, errors);
  validateLocalized('mr', obj.mr, errors);

  if (errors.length > 0) {
    return { ok: false, errors };
  }

  return { ok: true, data: obj as unknown as EnrichedNewsPayload };
}
