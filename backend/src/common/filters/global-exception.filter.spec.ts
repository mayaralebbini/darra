import {
  ArgumentsHost,
  HttpException,
  HttpStatus,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { Response } from 'express';

import {
  INTERNAL_SERVER_ERROR_CODE,
  INTERNAL_SERVER_ERROR_MESSAGE,
} from '../constants/response.constants';
import { GlobalExceptionFilter } from './global-exception.filter';

describe('GlobalExceptionFilter', () => {
  function createHttpContext() {
    const statusMock = jest.fn();
    const jsonMock = jest.fn();

    const response = {
      status: statusMock,
      json: jsonMock,
    } as unknown as Response;

    statusMock.mockReturnValue(response);

    const host = {
      switchToHttp: () => ({
        getResponse: () => response,
      }),
    } as unknown as ArgumentsHost;

    return {
      host,
      statusMock,
      jsonMock,
    };
  }

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('preserves an explicit structured application 503 error', () => {
    const filter = new GlobalExceptionFilter();
    const { host, statusMock, jsonMock } = createHttpContext();

    filter.catch(
      new ServiceUnavailableException({
        code: 'SETTINGS_UNAVAILABLE',
        message: 'Your account settings are temporarily unavailable.',
        errors: [],
      }),
      host,
    );

    expect(statusMock).toHaveBeenCalledWith(HttpStatus.SERVICE_UNAVAILABLE);

    expect(jsonMock).toHaveBeenCalledWith({
      success: false,
      code: 'SETTINGS_UNAVAILABLE',
      message: 'Your account settings are temporarily unavailable.',
      errors: [],
    });
  });

  it('masks an unstructured 503 response', () => {
    const filter = new GlobalExceptionFilter();
    const { host, statusMock, jsonMock } = createHttpContext();

    filter.catch(
      new HttpException(
        'Sensitive upstream failure',
        HttpStatus.SERVICE_UNAVAILABLE,
      ),
      host,
    );

    expect(statusMock).toHaveBeenCalledWith(HttpStatus.SERVICE_UNAVAILABLE);

    expect(jsonMock).toHaveBeenCalledWith({
      success: false,
      code: INTERNAL_SERVER_ERROR_CODE,
      message: INTERNAL_SERVER_ERROR_MESSAGE,
      errors: [],
    });
  });

  it('masks an unexpected non-HTTP exception', () => {
    jest.spyOn(Logger.prototype, 'error').mockImplementation(() => undefined);

    const filter = new GlobalExceptionFilter();
    const { host, statusMock, jsonMock } = createHttpContext();

    filter.catch(new Error('Sensitive database failure'), host);

    expect(statusMock).toHaveBeenCalledWith(HttpStatus.INTERNAL_SERVER_ERROR);

    expect(jsonMock).toHaveBeenCalledWith({
      success: false,
      code: INTERNAL_SERVER_ERROR_CODE,
      message: INTERNAL_SERVER_ERROR_MESSAGE,
      errors: [],
    });
  });
});
